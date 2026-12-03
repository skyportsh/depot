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

FROM        --platform=$TARGETOS/$TARGETARCH node:22-alpine@sha256:1314fb30ec37592d5845e5a160d522c0e680972aa534549940b8d73bde88481a

LABEL       author="Skyport" maintainer="container@skyport"

LABEL       org.opencontainers.image.authors="container@skyport"
LABEL       org.opencontainers.image.source="https://github.com/skyportsh/depot"
LABEL       org.opencontainers.image.licenses=MIT

# Uptime Kuma on Node.js 22 (upstream's Node 18 is end-of-life), with chromium for browser
# monitors, cloudflared for tunnels and apprise for notifications.
RUN         apk upgrade --no-cache \
                && apk add --no-cache autoconf automake build-base ca-certificates chromium curl bind-tools ffmpeg g++ git \
                    gnupg iproute2 iputils-ping libtool musl musl-utils musl-locales python3 python3-dev py3-pip pipx \
                    sqlite tzdata zip libc6-compat tini \
                && npm install -g npm@10 \
                && adduser -D -h /home/container container

# cloudflared, pinned and verified against the SHA-256 published in its release notes.
ARG         TARGETARCH
ARG         CLOUDFLARED_VERSION=2026.12.0
ARG         CLOUDFLARED_SHA256_AMD64=55a73f40dfac9bee4a3bde83d8e8ff9364ba35816c4921adca949dc4fb9ba3ef
ARG         CLOUDFLARED_SHA256_ARM64=113022beb797eb4bb1fa4a32f451aac7ea013dbfad1a55ee22b59c424bf2d373
RUN         case "${TARGETARCH}" in \
                amd64) sum="${CLOUDFLARED_SHA256_AMD64}" ;; \
                arm64) sum="${CLOUDFLARED_SHA256_ARM64}" ;; \
                *) echo "unsupported architecture ${TARGETARCH}"; exit 1 ;; \
            esac \
                && curl -fsSL -o /usr/bin/cloudflared "https://github.com/cloudflare/cloudflared/releases/download/${CLOUDFLARED_VERSION}/cloudflared-linux-${TARGETARCH}" \
                && echo "${sum}  /usr/bin/cloudflared" | sha256sum -c - \
                && chmod +x /usr/bin/cloudflared

# apprise is installed system-wide (upstream's /root/.local is not readable by the container user).
ENV         PIPX_HOME=/opt/pipx PIPX_BIN_DIR=/usr/local/bin
RUN         pipx install apprise

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL  SIGINT

COPY        --chown=container:container ./entrypoint.sh /entrypoint.sh
RUN         chmod +x /entrypoint.sh
ENTRYPOINT  [ "/sbin/tini", "-g", "--" ]
CMD         [ "/bin/ash", "/entrypoint.sh" ]
