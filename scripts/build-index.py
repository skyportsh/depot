#!/usr/bin/env python3
"""Builds the depot index the Skyport panel reads: the cargo catalog and each image's build history.

    scripts/build-index.py --check
        Validates cargo/*.json against images.txt (run on every pull request).

    scripts/build-index.py --previous old/index.json --records records/ --commit SHA --out index.json
        Merges the builds CI just published (records/*.json, written by tests/run.sh --publish) into
        the history of the previous index, and writes the new index.

The index is published on the `index` branch, at
https://raw.githubusercontent.com/skyportsh/depot/index/index.json

Format (schema 1):
    {
      "schema": 1, "generated_at": "...", "commit": "...", "source_url": "...",
      "categories": [{"key", "label", "description"}],
      "items": [{"key", "version", "changelog": [{"version", "date", "changes": [...]}], ...}],
      "images": [{"id", "image", "platforms": [...], "builds": [
          {"tag", "digest", "built_at", "commit", "changes": [...]}   # newest first
      ]}]
    }

Python 3.9+, standard library only.
"""

import argparse
import datetime
import glob
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCHEMA = 1
KEEP_BUILDS = 30
REBUILT = "Rebuilt on the latest base image and security updates."
REQUIRED = ("key", "version", "changelog", "category", "name", "author", "description", "startup", "docker_images")


def manifest():
    """images.txt as a list of dicts, in file order."""
    images = []
    with open(os.path.join(ROOT, "images.txt"), encoding="utf-8") as handle:
        for line in handle:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            columns = [column.strip() for column in line.split("|")]
            columns += [""] * (10 - len(columns))
            images.append(
                {
                    "id": columns[0],
                    "context": columns[1],
                    "dockerfile": columns[2],
                    "image": columns[3],
                    "platforms": [platform for platform in columns[4].split(",") if platform],
                }
            )
    return images


def load_cargo():
    """The categories and the cargo entries, in category order, then by name."""
    with open(os.path.join(ROOT, "cargo", "categories.json"), encoding="utf-8") as handle:
        categories = json.load(handle)
    items = []
    for path in sorted(glob.glob(os.path.join(ROOT, "cargo", "*.json"))):
        if os.path.basename(path) == "categories.json":
            continue
        with open(path, encoding="utf-8") as handle:
            item = json.load(handle)
        item["_path"] = os.path.relpath(path, ROOT)
        items.append(item)
    order = [category["key"] for category in categories.get("categories", [])]
    rank = lambda item: order.index(item.get("category")) if item.get("category") in order else len(order)
    items.sort(key=lambda item: (rank(item), str(item.get("name", "")).lower(), str(item.get("key", ""))))
    return categories, items


def problems(categories, items, images):
    """Everything wrong with the cargo entries, as messages."""
    found = []
    category_keys = {category["key"] for category in categories.get("categories", [])}
    published = {image["image"] for image in images}
    seen = set()
    for item in items:
        where = item["_path"]
        for key in REQUIRED:
            if key not in item:
                found.append(f"{where}: missing '{key}'")
        key = item.get("key", "")
        if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", key or ""):
            found.append(f"{where}: key '{key}' must be lowercase words separated by dashes")
        if os.path.basename(where) != f"{key}.json":
            found.append(f"{where}: the file must be named {key}.json")
        if key in seen:
            found.append(f"{where}: duplicate key '{key}'")
        seen.add(key)
        if item.get("category") not in category_keys:
            found.append(f"{where}: unknown category '{item.get('category')}' (see cargo/categories.json)")

        version = item.get("version")
        if not isinstance(version, int) or isinstance(version, bool) or version < 1:
            found.append(f"{where}: 'version' must be a whole number from 1")
        changelog = item.get("changelog")
        if not isinstance(changelog, list) or not changelog:
            found.append(f"{where}: 'changelog' must list at least one release")
        else:
            versions = [entry.get("version") for entry in changelog if isinstance(entry, dict)]
            if versions != sorted(versions, reverse=True) or len(set(versions)) != len(versions):
                found.append(f"{where}: changelog entries must be newest first, one per version")
            if versions and versions[0] != version:
                found.append(f"{where}: the first changelog entry must describe version {version}")
            for entry in changelog:
                if not isinstance(entry, dict):
                    found.append(f"{where}: changelog entries must be objects")
                    continue
                try:
                    datetime.date.fromisoformat(str(entry.get("date", "")))
                except ValueError:
                    found.append(f"{where}: changelog version {entry.get('version')} needs a YYYY-MM-DD date")
                changes = entry.get("changes")
                if not isinstance(changes, list) or not changes or not all(isinstance(c, str) and c for c in changes):
                    found.append(f"{where}: changelog version {entry.get('version')} needs a list of changes")

        docker_images = item.get("docker_images")
        if not isinstance(docker_images, dict) or not docker_images:
            found.append(f"{where}: 'docker_images' must map labels to images")
        else:
            for label, image in docker_images.items():
                if image.startswith("ghcr.io/skyportsh/") and image not in published:
                    found.append(f"{where}: image '{image}' ({label}) is not in images.txt")
    return found


def git(*args):
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout


def changes_between(previous, commit, paths):
    """Subjects of the commits that touched `paths` after `previous`, up to `commit`."""
    if previous:
        try:
            git("cat-file", "-e", f"{previous}^{{commit}}")
            span = [f"{previous}..{commit}"]
        except subprocess.CalledProcessError:
            span = ["-n", "5", commit]
    else:
        span = ["-n", "5", commit]
    try:
        output = git("log", "--no-merges", "--format=%s", *span, "--", *paths)
    except subprocess.CalledProcessError:
        return []
    return [line for line in output.splitlines() if line.strip()][:20]


def merge_builds(previous_images, records, images, commit):
    """Each image's history with the new records added (newest first)."""
    by_id = {image["id"]: image for image in previous_images}
    merged = []
    for image in images:
        builds = list(by_id.get(image["id"], {}).get("builds", []))
        for record in sorted(records.get(image["id"], []), key=lambda record: record["built_at"]):
            if any(build["digest"] == record["digest"] for build in builds):
                continue
            last = builds[0]["commit"] if builds else None
            paths = sorted({image["context"], os.path.dirname(image["dockerfile"])} - {""})
            changes = changes_between(last, record.get("commit") or commit, paths) or [REBUILT]
            builds.insert(
                0,
                {
                    "tag": record["tag"],
                    "digest": record["digest"],
                    "built_at": record["built_at"],
                    "commit": record.get("commit") or commit,
                    "changes": changes,
                },
            )
        merged.append(
            {
                "id": image["id"],
                "image": image["image"],
                "platforms": image["platforms"],
                "builds": builds[:KEEP_BUILDS],
            }
        )
    return merged


def read_records(directory):
    """The build records under `directory`, by image id."""
    records = {}
    if not directory:
        return records
    for path in glob.glob(os.path.join(directory, "**", "*.json"), recursive=True):
        with open(path, encoding="utf-8") as handle:
            record = json.load(handle)
        if not record.get("digest", "").startswith("sha256:"):
            print(f"skipping {path}: no digest", file=sys.stderr)
            continue
        records.setdefault(record["id"], []).append(record)
    return records


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true", help="only validate cargo/*.json")
    parser.add_argument("--previous", help="the index.json published before")
    parser.add_argument("--records", help="directory of build records from tests/run.sh --publish")
    parser.add_argument("--commit", help="the commit being published")
    parser.add_argument("--out", help="where to write the new index.json")
    args = parser.parse_args()

    images = manifest()
    categories, items = load_cargo()
    found = problems(categories, items, images)
    if found:
        print("\n".join(found), file=sys.stderr)
        return 1
    if args.check:
        print(f"{len(items)} cargo entries and {len(images)} images are valid.")
        return 0
    if not args.out or not args.commit:
        parser.error("--out and --commit are required unless --check is given")

    previous = {}
    if args.previous and os.path.exists(args.previous):
        with open(args.previous, encoding="utf-8") as handle:
            previous = json.load(handle)

    index = {
        "schema": SCHEMA,
        "generated_at": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "commit": args.commit,
        "source_url": categories.get("source_url", "https://github.com/skyportsh/depot"),
        "categories": categories.get("categories", []),
        "items": [{key: value for key, value in item.items() if key != "_path"} for item in items],
        "images": merge_builds(previous.get("images", []), read_records(args.records), images, args.commit),
    }
    with open(args.out, "w", encoding="utf-8") as handle:
        json.dump(index, handle, indent=2, ensure_ascii=False)
        handle.write("\n")
    built = sum(len(image["builds"]) for image in index["images"])
    print(f"Wrote {args.out}: {len(index['items'])} cargo entries, {len(index['images'])} images, {built} builds.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
