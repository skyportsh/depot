#
# Copyright (c) 2024-2026 Matt James, the Matt James Foundation (MJF) and contributors
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#

# Generic Wine image (winehq-staging) on the depot Debian 13 image.
ARG         BASE_IMAGE=ghcr.io/skyportsh/images:debian
FROM        --platform=$TARGETOS/$TARGETARCH ${BASE_IMAGE}

LABEL       author="Skyport" maintainer="container@skyport"

LABEL       org.opencontainers.image.authors="container@skyport"
LABEL       org.opencontainers.image.source="https://github.com/skyportsh/depot"
LABEL       org.opencontainers.image.licenses=MIT

USER        root

ENV         DEBIAN_FRONTEND=noninteractive

RUN         dpkg --add-architecture i386 \
                && apt-get update \
                && apt-get install -y --no-install-recommends ca-certificates curl gnupg2 numactl tzdata libntlm0 winbind \
                    xvfb xauth python3 libncurses6 libncurses6:i386 libsdl2-2.0-0 libsdl2-2.0-0:i386 cabextract \
                && mkdir -pm755 /etc/apt/keyrings \
                && curl -fsSL -o /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key \
                && curl -fsSL -o /etc/apt/sources.list.d/winehq-trixie.sources https://dl.winehq.org/wine-builds/debian/dists/trixie/winehq-trixie.sources \
                && apt-get update \
                && apt-get install -y --install-recommends winehq-staging \
                && rm -rf /var/lib/apt/lists/*

# RCON client (gorcon/rcon-cli), pinned and verified against the release's checksum.txt (MD5 only upstream).
ARG         RCON_VERSION=0.10.3
ARG         RCON_MD5=8601c70dcab2f90cd842c127f700e398
RUN         cd /tmp \
                && curl -fsSL -o rcon.tar.gz "https://github.com/gorcon/rcon-cli/releases/download/v${RCON_VERSION}/rcon-${RCON_VERSION}-amd64_linux.tar.gz" \
                && echo "${RCON_MD5}  rcon.tar.gz" | md5sum -c - \
                && tar -xzf rcon.tar.gz \
                && mv "rcon-${RCON_VERSION}-amd64_linux/rcon" /usr/local/bin/rcon \
                && rm -rf rcon.tar.gz "rcon-${RCON_VERSION}-amd64_linux"

# winetricks, pinned to a release tag and verified by SHA-256.
ARG         WINETRICKS_VERSION=20260125
ARG         WINETRICKS_SHA256=431f82fc74000e6c864409f1d8fb495d696c03928808e3e8acffc45179312a7b
RUN         curl -fsSL -o /usr/sbin/winetricks "https://raw.githubusercontent.com/Winetricks/winetricks/${WINETRICKS_VERSION}/src/winetricks" \
                && echo "${WINETRICKS_SHA256}  /usr/sbin/winetricks" | sha256sum -c - \
                && chmod +x /usr/sbin/winetricks

ENV         WINEPREFIX=/home/container/.wine
ENV         WINEDLLOVERRIDES="mscoree,mshtml="
ENV         DISPLAY=:0
ENV         DISPLAY_WIDTH=1024
ENV         DISPLAY_HEIGHT=768
ENV         DISPLAY_DEPTH=16
ENV         AUTO_UPDATE=1
ENV         XVFB=1

# Upstream always installs the Steamworks redistributable (app 1007) with the game.
ENV         UPDATE_STEAMWORKS=1

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

COPY        ./entrypoint.sh /entrypoint.sh
CMD         [ "/bin/bash", "/entrypoint.sh" ]
