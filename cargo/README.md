# Depot cargo

Ready-made cargo (server types) that Skyport panels can install from the depot. There is one file
per entry, `<key>.json`. The categories are in `categories.json`.

CI checks every file (`scripts/build-index.py --check`) and publishes the catalog together with each
image's build history to the `index` branch:
https://raw.githubusercontent.com/skyportsh/depot/index/index.json

Panels read that index, show which installed cargo has an update, and apply the update when an
admin asks.

## Changing an entry

Every change that panels should pick up needs a new version:

1. Change the entry.
2. Increase `version` by one.
3. Add a changelog entry for it at the top of `changelog`:

```json
"version": 2,
"changelog": [
    {
        "version": 2,
        "date": "2026-12-20",
        "changes": ["Java 25 image", "Accept the EULA before the first start"]
    },
    {
        "version": 1,
        "date": "2026-12-04",
        "changes": ["Added to the depot."]
    }
]
```

The panel updates the cargo's startup command, images, configuration, install script and variable
definitions. Servers keep their variable values.

## Adding an entry

Copy a similar entry, give it a new `key` (and file name), start at `"version": 1`, and use images
listed in `images.txt`. Run `scripts/build-index.py --check` before opening a pull request.
