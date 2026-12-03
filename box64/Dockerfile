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

ARG         BASE_IMAGE=ghcr.io/skyportsh/images:debian_bookworm
FROM        --platform=$TARGETOS/$TARGETARCH ${BASE_IMAGE}

LABEL       author="Skyport" maintainer="container@skyport"

LABEL       org.opencontainers.image.authors="container@skyport"
LABEL       org.opencontainers.image.source="https://github.com/skyportsh/depot"
LABEL       org.opencontainers.image.licenses=MIT

ENV         DEBIAN_FRONTEND=noninteractive

USER        root
RUN         apt-get update \
                && apt-get install -y --no-install-recommends ca-certificates curl gnupg tzdata iproute2 net-tools \
                    libc++1 libc6 libatomic1 libsdl1.2debian libsdl2-2.0-0 libsdl2-mixer-2.0-0 libsdl2-image-2.0-0 \
                    libfontconfig1 libicu72 libunwind8 libssl3 sqlite3 libsqlite3-0 libmariadb3 libduktape207 \
                    libevent-2.1-7 libzip4 liblzo2-2 libgdiplus libstdc++6 cabextract xz-utils zip unzip binutils ffmpeg \
                && curl -fsSL https://ryanfortner.github.io/box64-debs/KEY.gpg \
                    | gpg --dearmor -o /usr/share/keyrings/box64-debs-archive-keyring.gpg \
                && echo "deb [signed-by=/usr/share/keyrings/box64-debs-archive-keyring.gpg] https://ryanfortner.github.io/box64-debs/debian ./" \
                    > /etc/apt/sources.list.d/box64.list \
                && apt-get update \
                && apt-get install -y --no-install-recommends box64-rpi4arm64 \
                && rm -rf /var/lib/apt/lists/*

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

COPY        ./entrypoint.sh /entrypoint.sh
CMD         [ "/bin/bash", "/entrypoint.sh" ]
