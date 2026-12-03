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

FROM        --platform=$TARGETOS/$TARGETARCH dart:2.18@sha256:ff4b8ee44567352ead890bc192699791c7574c67333b72598de830118c960a5c

LABEL       author="Skyport" maintainer="container@skyport"

LABEL       org.opencontainers.image.authors="container@skyport"
LABEL       org.opencontainers.image.source="https://github.com/skyportsh/depot"
LABEL       org.opencontainers.image.licenses=MIT

ENV         DEBIAN_FRONTEND=noninteractive

RUN         . /etc/os-release \
                && case "${VERSION_CODENAME}" in \
                    stretch | buster | bullseye) \
                        for f in /etc/apt/sources.list /etc/apt/sources.list.d/*; do \
                            [ -f "$f" ] && sed -i -e 's#deb.debian.org#archive.debian.org#g' -e 's#security.debian.org#archive.debian.org#g' -e '/-updates/d' "$f"; \
                        done; \
                        echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99archive ;; \
                esac

RUN         apt-get update \
                && apt-get upgrade -y \
                && apt-get install -y --no-install-recommends iproute2 git ca-certificates curl tzdata \
                && rm -rf /var/lib/apt/lists/* \
                && useradd -m -d /home/container container

USER        container
ENV         USER=container HOME=/home/container
# The official image puts /root/.pub-cache/bin on PATH, which the container user cannot
# read (exec then fails with 126 instead of 127): use a pub cache in the home directory.
ENV         PUB_CACHE=/home/container/.pub-cache \
            PATH=/usr/lib/dart/bin:/home/container/.pub-cache/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
WORKDIR     /home/container
ENV         YOLK_EOL_NAG_WARNING=1

COPY        ./entrypoint.sh /entrypoint.sh
CMD         [ "/bin/bash", "/entrypoint.sh" ]
