# Skyport Depot

Skyport Depot is Skyport's maintained fork of [Pterodactyl Yolks](https://github.com/pterodactyl/yolks).
It contains the container images used by Skyport for game servers, installers, and language runtimes.

Images are published to GitHub Container Registry under the Skyport namespace:

- `ghcr.io/skyportsh/images` — runtimes, base systems, databases, Wine, bots and voice servers
- `ghcr.io/skyportsh/games` — game-specific images
- `ghcr.io/skyportsh/installers` — images that run cargo install scripts
- `ghcr.io/skyportsh/steamcmd` — SteamCMD runtimes (Debian, Ubuntu, Steam Runtime sniper, .NET, Proton)
- `ghcr.io/skyportsh/apps` — self-hosted applications (Uptime Kuma)

## Fork status

This repository is a fork-in-spirit of Pterodactyl Yolks and keeps the same overall layout so upstream image changes
are easy to track and port. Skyport-specific branding, metadata, logging prompts, and GHCR publishing targets live here.

## Image spaces

- `oses` — base images with common packages and the standard `container` user.
- `games` — images for specific games.
- `installers` — images used by installer scripts.
- `steamcmd` — SteamCMD bases that update the server before starting it.
- `java`, `nodejs`, `nodejs_debian`, `python`, `python_debian`, `go`, `rust`, `dotnet`, `mono`, `bun`, `dart`,
  `elixir`, `erlang`, `box64` — language runtimes (`nodejs`/`python` are Alpine, the `_debian` variants Debian).
- `mariadb`, `mongodb`, `postgres`, `redis` — database servers running in the foreground as `container`.
- `wine`, `bot`, `apps`, `voice` — Wine prefixes, chat bots, self-hosted apps and voice servers.

Every entrypoint uses the same startup contract: `{{VARIABLE}}` placeholders in `STARTUP` are replaced by the
container's environment, values are never evaluated as shell code, and the command is `exec`'d so it receives
stop signals directly. Startup commands therefore can't chain commands with `;`, `&&` or `&`.

Unless otherwise noted, images are built for both `linux/amd64` and `linux/arm64`.

## Tests and publishing

Every image is described in [`images.txt`](images.txt) and **must pass its test profile before it is published**.
The profiles live in [`tests/profiles`](tests/profiles) and check, among other things: the non-root `container` user,
the entrypoint contract (`STARTUP` placeholders, `TZ`, `INTERNAL_IP`, exit codes, no shell injection through variable
values), the runtime version (Java/Node/Go/Python), toolchains, CA certificates, and for games the update and RCON flows.

The optional end-to-end tests (`DEPOT_TEST_E2E=1`, always on in CI) install and start real software the way the panel does:
the catalog's Minecraft install script runs in `installers:debian`, then a real Minecraft server boots on every Java image;
steamcmd is installed and logs in to Steam on the Rust and Source images; Node, Python and Go images install a real
package/module from their registry.

Run them locally (Docker required):

```bash
tests/run.sh                    # build + test everything on the host platform
tests/run.sh java-21 nodejs-20  # only these images (dependencies included)
tests/run.sh --all-platforms    # test every declared platform (QEMU when needed)
tests/run.sh --jobs 4           # test up to 4 independent images in parallel
DEPOT_TEST_E2E=1 tests/run.sh   # also run the end-to-end tests (needs internet)
tests/run.sh --list             # list image ids
```

GitHub Actions (`.github/workflows/images.yml`) runs the same script on every pull request (build + test, no push)
and, on `master`, on a monthly schedule or on manual dispatch (build + test + push). Images are pushed to GHCR only
when all their tests pass, with a floating tag (`java_21`) and an immutable dated tag (`java_21-20261121`).
Every image also has a size budget in `images.txt`; a test run fails when an image grows past it.
Only the images affected by a change are rebuilt on push and pull requests: a change in `go/1.22/` rebuilds `go-1.22`
only, a file shared by a family (`java/entrypoint.sh`) rebuilds that family, a test profile or end-to-end change rebuilds a
sample of the images it covers, and a change to the test framework or the workflow rebuilds one image per profile.
Documentation-only changes rebuild nothing. The monthly run rebuilds everything to pick up base image security updates,
and a manual run can target specific images (`images` input, e.g. `java-21 go-1.22`, empty = everything).

End-of-life runtimes (Node 12-20, Go 1.14-1.24, Python 3.7-3.10, ...) are kept for compatibility and rebuilt on the
latest available upstream tag, but they no longer receive upstream security fixes. Their images set
`YOLK_EOL_NAG_WARNING=1` (as upstream Yolks does): the entrypoint prints a deprecation notice and waits
`YOLK_EOL_NAG_DELAY` seconds (default 10) before starting the server.

## Available images

Generated from [`images.txt`](images.txt) (the manifest CI builds from). Platforms: `amd64` and/or `arm64`.

### Base systems

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:alpine` | [`oses/alpine`](oses/alpine) | amd64, arm64 |
| `ghcr.io/skyportsh/images:debian` | [`oses/debian`](oses/debian) | amd64, arm64 |
| `ghcr.io/skyportsh/images:debian-dev` | [`oses/debian`](oses/debian) | amd64, arm64 |

### Installers

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/installers:alpine` | [`installers/alpine`](installers/alpine) | amd64, arm64 |
| `ghcr.io/skyportsh/installers:debian` | [`installers/debian`](installers/debian) | amd64 |

### Go

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:go_1.14` | [`go/1.14`](go/1.14) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.15` | [`go/1.15`](go/1.15) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.16` | [`go/1.16`](go/1.16) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.17` | [`go/1.17`](go/1.17) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.18` | [`go/1.18`](go/1.18) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.19` | [`go/1.19`](go/1.19) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.20` | [`go/1.20`](go/1.20) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.21` | [`go/1.21`](go/1.21) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.22` | [`go/1.22`](go/1.22) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.23` | [`go/1.23`](go/1.23) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.24` | [`go/1.24`](go/1.24) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.25` | [`go/1.25`](go/1.25) | amd64, arm64 |
| `ghcr.io/skyportsh/images:go_1.26` | [`go/1.26`](go/1.26) | amd64, arm64 |

### Java (Temurin)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:java_8` | [`java/8`](java/8) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_11` | [`java/11`](java/11) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_16` | [`java/16`](java/16) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_17` | [`java/17`](java/17) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_18` | [`java/18`](java/18) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_19` | [`java/19`](java/19) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_21` | [`java/21`](java/21) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_22` | [`java/22`](java/22) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_23` | [`java/23`](java/23) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_24` | [`java/24`](java/24) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_25` | [`java/25`](java/25) | amd64, arm64 |

### Java (Temurin, JRE only: smaller, no javac)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:java_8_jre` | [`java/8-jre`](java/8-jre) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_11_jre` | [`java/11-jre`](java/11-jre) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_17_jre` | [`java/17-jre`](java/17-jre) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_21_jre` | [`java/21-jre`](java/21-jre) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_25_jre` | [`java/25-jre`](java/25-jre) | amd64, arm64 |

### Java (OpenJ9 / Semeru)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:java_8j9` | [`java/8j9`](java/8j9) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_11j9` | [`java/11j9`](java/11j9) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_16j9` | [`java/16j9`](java/16j9) | amd64 |
| `ghcr.io/skyportsh/images:java_17j9` | [`java/17j9`](java/17j9) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_18j9` | [`java/18j9`](java/18j9) | amd64, arm64 |
| `ghcr.io/skyportsh/images:java_19j9` | [`java/19j9`](java/19j9) | amd64, arm64 |

### Node.js

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:nodejs_12` | [`nodejs/12`](nodejs/12) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_14` | [`nodejs/14`](nodejs/14) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_15` | [`nodejs/15`](nodejs/15) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_16` | [`nodejs/16`](nodejs/16) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_17` | [`nodejs/17`](nodejs/17) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_18` | [`nodejs/18`](nodejs/18) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_20` | [`nodejs/20`](nodejs/20) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_22` | [`nodejs/22`](nodejs/22) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_24` | [`nodejs/24`](nodejs/24) | amd64, arm64 |

### Python

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:python_3.7` | [`python/3.7`](python/3.7) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.8` | [`python/3.8`](python/3.8) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.9` | [`python/3.9`](python/3.9) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.10` | [`python/3.10`](python/3.10) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.11` | [`python/3.11`](python/3.11) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.12` | [`python/3.12`](python/3.12) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.13` | [`python/3.13`](python/3.13) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.14` | [`python/3.14`](python/3.14) | amd64, arm64 |

### Games

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/games:rust` | [`games/rust`](games/rust) | amd64 |
| `ghcr.io/skyportsh/games:source` | [`games/source`](games/source) | amd64 |
| `ghcr.io/skyportsh/games:hytale` | [`games/hytale`](games/hytale) | amd64 |

### Base systems (tini, from Yolks)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:debian_trixie` | [`oses/debian`](oses/debian) | amd64, arm64 |
| `ghcr.io/skyportsh/images:alpine_tini` | [`oses/alpine_tini`](oses/alpine_tini) | amd64, arm64 |
| `ghcr.io/skyportsh/images:debian_bookworm` | [`oses/debian_bookworm`](oses/debian_bookworm) | amd64, arm64 |
| `ghcr.io/skyportsh/images:ubuntu_24.04` | [`oses/ubuntu_24.04`](oses/ubuntu_24.04) | amd64, arm64 |

### Installers (from Yolks)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/installers:debian_bookworm` | [`installers/debian_bookworm`](installers/debian_bookworm) | amd64, arm64 |
| `ghcr.io/skyportsh/installers:ubuntu` | [`installers/ubuntu`](installers/ubuntu) | amd64, arm64 |

### SteamCMD (amd64)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/steamcmd:debian` | [`steamcmd/debian`](steamcmd/debian) | amd64 |
| `ghcr.io/skyportsh/steamcmd:ubuntu` | [`steamcmd/ubuntu`](steamcmd/ubuntu) | amd64 |
| `ghcr.io/skyportsh/steamcmd:ubuntu_24.04` | [`steamcmd/ubuntu_24.04`](steamcmd/ubuntu_24.04) | amd64 |
| `ghcr.io/skyportsh/steamcmd:dotnet` | [`steamcmd/dotnet`](steamcmd/dotnet) | amd64 |
| `ghcr.io/skyportsh/steamcmd:sniper` | [`steamcmd/sniper`](steamcmd/sniper) | amd64 |
| `ghcr.io/skyportsh/steamcmd:proton` | [`steamcmd/proton`](steamcmd/proton) | amd64 |

### Voice

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:voice_mumble` | [`voice/mumble`](voice/mumble) | amd64, arm64 |

### Bun

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:bun_latest` | [`bun/latest`](bun/latest) | amd64, arm64 |
| `ghcr.io/skyportsh/images:bun_canary` | [`bun/canary`](bun/canary) | amd64, arm64 |

### Dart

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:dart_2.17` | [`dart/2.17`](dart/2.17) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dart_2.18` | [`dart/2.18`](dart/2.18) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dart_2.19` | [`dart/2.19`](dart/2.19) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dart_3.3` | [`dart/3.3`](dart/3.3) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dart_stable` | [`dart/stable`](dart/stable) | amd64, arm64 |

### .NET (SDK, verified against Microsoft's release metadata)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:dotnet_2.1` | [`dotnet/2.1`](dotnet/2.1) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dotnet_3.1` | [`dotnet/3.1`](dotnet/3.1) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dotnet_5` | [`dotnet/5`](dotnet/5) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dotnet_6` | [`dotnet/6`](dotnet/6) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dotnet_7` | [`dotnet/7`](dotnet/7) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dotnet_8` | [`dotnet/8`](dotnet/8) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dotnet_9` | [`dotnet/9`](dotnet/9) | amd64, arm64 |
| `ghcr.io/skyportsh/images:dotnet_10` | [`dotnet/10`](dotnet/10) | amd64, arm64 |

### Elixir

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:elixir_1.12` | [`elixir/1.12`](elixir/1.12) | amd64, arm64 |
| `ghcr.io/skyportsh/images:elixir_1.13` | [`elixir/1.13`](elixir/1.13) | amd64, arm64 |
| `ghcr.io/skyportsh/images:elixir_1.14` | [`elixir/1.14`](elixir/1.14) | amd64, arm64 |
| `ghcr.io/skyportsh/images:elixir_1.15` | [`elixir/1.15`](elixir/1.15) | amd64, arm64 |
| `ghcr.io/skyportsh/images:elixir_latest` | [`elixir/latest`](elixir/latest) | amd64, arm64 |

### Erlang/OTP (Alpine)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:erlang_22` | [`erlang/22`](erlang/22) | amd64, arm64 |
| `ghcr.io/skyportsh/images:erlang_23` | [`erlang/23`](erlang/23) | amd64, arm64 |
| `ghcr.io/skyportsh/images:erlang_24` | [`erlang/24`](erlang/24) | amd64, arm64 |
| `ghcr.io/skyportsh/images:erlang_25` | [`erlang/25`](erlang/25) | amd64, arm64 |
| `ghcr.io/skyportsh/images:erlang_26` | [`erlang/26`](erlang/26) | amd64, arm64 |

### Mono

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:mono_latest` | [`mono/latest`](mono/latest) | amd64, arm64 |

### Rust (language toolchains, rustup)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:rust_1.31` | [`rust/1.31`](rust/1.31) | amd64, arm64 |
| `ghcr.io/skyportsh/images:rust_1.56` | [`rust/1.56`](rust/1.56) | amd64, arm64 |
| `ghcr.io/skyportsh/images:rust_1.60` | [`rust/1.60`](rust/1.60) | amd64, arm64 |
| `ghcr.io/skyportsh/images:rust_latest` | [`rust/latest`](rust/latest) | amd64, arm64 |

### box64 (x86_64 emulation on arm64)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:box64` | [`box64`](box64) | arm64 |

### Node.js (Debian)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:nodejs_12_debian` | [`nodejs_debian/12`](nodejs_debian/12) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_14_debian` | [`nodejs_debian/14`](nodejs_debian/14) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_16_debian` | [`nodejs_debian/16`](nodejs_debian/16) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_17_debian` | [`nodejs_debian/17`](nodejs_debian/17) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_18_debian` | [`nodejs_debian/18`](nodejs_debian/18) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_19_debian` | [`nodejs_debian/19`](nodejs_debian/19) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_20_debian` | [`nodejs_debian/20`](nodejs_debian/20) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_21_debian` | [`nodejs_debian/21`](nodejs_debian/21) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_22_debian` | [`nodejs_debian/22`](nodejs_debian/22) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_23_debian` | [`nodejs_debian/23`](nodejs_debian/23) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_24_debian` | [`nodejs_debian/24`](nodejs_debian/24) | amd64, arm64 |
| `ghcr.io/skyportsh/images:nodejs_25_debian` | [`nodejs_debian/25`](nodejs_debian/25) | amd64, arm64 |

### Python (Debian)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:python_2.7_debian` | [`python_debian/2.7`](python_debian/2.7) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.7_debian` | [`python_debian/3.7`](python_debian/3.7) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.8_debian` | [`python_debian/3.8`](python_debian/3.8) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.9_debian` | [`python_debian/3.9`](python_debian/3.9) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.10_debian` | [`python_debian/3.10`](python_debian/3.10) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.11_debian` | [`python_debian/3.11`](python_debian/3.11) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.12_debian` | [`python_debian/3.12`](python_debian/3.12) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.13_debian` | [`python_debian/3.13`](python_debian/3.13) | amd64, arm64 |
| `ghcr.io/skyportsh/images:python_3.14_debian` | [`python_debian/3.14`](python_debian/3.14) | amd64, arm64 |

### MariaDB

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:mariadb_10.6` | [`mariadb/10.6`](mariadb/10.6) | amd64, arm64 |
| `ghcr.io/skyportsh/images:mariadb_10.11` | [`mariadb/10.11`](mariadb/10.11) | amd64, arm64 |
| `ghcr.io/skyportsh/images:mariadb_11.4` | [`mariadb/11.4`](mariadb/11.4) | amd64, arm64 |
| `ghcr.io/skyportsh/images:mariadb_11.6` | [`mariadb/11.6`](mariadb/11.6) | amd64, arm64 |
| `ghcr.io/skyportsh/images:mariadb_11.8` | [`mariadb/11.8`](mariadb/11.8) | amd64, arm64 |

### MongoDB

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:mongodb_7` | [`mongodb/7`](mongodb/7) | amd64, arm64 |
| `ghcr.io/skyportsh/images:mongodb_8` | [`mongodb/8`](mongodb/8) | amd64, arm64 |

### PostgreSQL (Alpine)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:postgres_13` | [`postgres/13`](postgres/13) | amd64, arm64 |
| `ghcr.io/skyportsh/images:postgres_14` | [`postgres/14`](postgres/14) | amd64, arm64 |
| `ghcr.io/skyportsh/images:postgres_15` | [`postgres/15`](postgres/15) | amd64, arm64 |
| `ghcr.io/skyportsh/images:postgres_16` | [`postgres/16`](postgres/16) | amd64, arm64 |
| `ghcr.io/skyportsh/images:postgres_17` | [`postgres/17`](postgres/17) | amd64, arm64 |
| `ghcr.io/skyportsh/images:postgres_18` | [`postgres/18`](postgres/18) | amd64, arm64 |

### Redis

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:redis_5` | [`redis/5`](redis/5) | amd64, arm64 |
| `ghcr.io/skyportsh/images:redis_6` | [`redis/6`](redis/6) | amd64, arm64 |
| `ghcr.io/skyportsh/images:redis_7` | [`redis/7`](redis/7) | amd64, arm64 |
| `ghcr.io/skyportsh/images:redis_8` | [`redis/8`](redis/8) | amd64, arm64 |

### Games (ported from Yolks)

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/games:altv` | [`games/altv`](games/altv) | amd64 |
| `ghcr.io/skyportsh/games:arma3` | [`games/arma3`](games/arma3) | amd64 |
| `ghcr.io/skyportsh/games:conan_exiles` | [`games/conan_exiles`](games/conan_exiles) | amd64 |
| `ghcr.io/skyportsh/games:dayz` | [`games/dayz`](games/dayz) | amd64 |
| `ghcr.io/skyportsh/games:minetest` | [`games/minetest`](games/minetest) | amd64, arm64 |
| `ghcr.io/skyportsh/games:mohaa` | [`games/mohaa`](games/mohaa) | amd64 |
| `ghcr.io/skyportsh/games:mta` | [`games/mta`](games/mta) | amd64, arm64 |
| `ghcr.io/skyportsh/games:samp` | [`games/samp`](games/samp) | amd64 |
| `ghcr.io/skyportsh/games:source_bookworm` | [`games/source_bookworm`](games/source_bookworm) | amd64 |
| `ghcr.io/skyportsh/games:valheim` | [`games/valheim`](games/valheim) | amd64 |

### Wine

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:wine_latest` | [`wine/latest`](wine/latest) | amd64 |
| `ghcr.io/skyportsh/images:wine_devel` | [`wine/devel`](wine/devel) | amd64 |
| `ghcr.io/skyportsh/images:wine_staging` | [`wine/staging`](wine/staging) | amd64 |

### Bots

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/images:bot_bastion` | [`bot/bastion`](bot/bastion) | amd64, arm64 |
| `ghcr.io/skyportsh/images:bot_parkertron` | [`bot/parkertron`](bot/parkertron) | amd64, arm64 |
| `ghcr.io/skyportsh/images:bot_red` | [`bot/red`](bot/red) | amd64, arm64 |
| `ghcr.io/skyportsh/images:bot_sinusbot` | [`bot/sinusbot`](bot/sinusbot) | amd64, arm64 |

### Apps

| Image | Directory | Platforms |
|---|---|---|
| `ghcr.io/skyportsh/apps:uptimekuma` | [`apps/uptimekuma`](apps/uptimekuma) | amd64, arm64 |

## Contributing

Add the image directory, a row in `images.txt` and, when no existing profile fits, a test profile in
`tests/profiles`. CI picks up the new row automatically; nothing else needs to be registered.
