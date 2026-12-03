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

FROM        --platform=$TARGETOS/$TARGETARCH node:19-bullseye-slim@sha256:f58f1fcf5c9ff9e3752993edb4ed6dbd35697124c85a43f3b97aa054500b0534

LABEL       author="Skyport" maintainer="container@skyport"

LABEL       org.opencontainers.image.authors="container@skyport"
LABEL       org.opencontainers.image.source="https://github.com/skyportsh/depot"
LABEL       org.opencontainers.image.licenses=MIT

# Debian 11 (bullseye) is out of support; its packages now live on archive.debian.org.
RUN         sed -i -e 's#deb.debian.org#archive.debian.org#g' -e 's#security.debian.org#archive.debian.org#g' \
                    -e '/bullseye-updates/d' /etc/apt/sources.list \
                && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99archive

ENV         DEBIAN_FRONTEND=noninteractive

RUN         apt-get update \
                && apt-get upgrade -y \
                && apt-get install -y --no-install-recommends \
                    build-essential ca-certificates curl dnsutils ffmpeg git iproute2 iputils-ping \
                    libnss3 libsqlite3-dev libtool openssl python3 python3-dev sqlite3 tar \
                    tini tzdata unzip zip \
                && rm -rf /var/lib/apt/lists/* \
                && useradd -m -d /home/container -s /bin/bash container

# TypeScript tooling, as in upstream Yolks. @types/node follows the runtime's major version (odd releases have no types of their own: the previous LTS's).
RUN         npm install --global --no-audit --no-fund npm@9 typescript ts-node @types/node@18 \
                && npm cache clean --force

USER        container
ENV         USER=container HOME=/home/container
ENV         YOLK_EOL_NAG_WARNING=1
WORKDIR     /home/container
STOPSIGNAL  SIGINT

COPY        ./entrypoint.sh /entrypoint.sh
# The official base image ships its own ENTRYPOINT: replace it. tini reaps zombies and forwards
# signals to the whole process group, so the process stops cleanly on the panel's stop signal.
ENTRYPOINT  [ "/usr/bin/tini", "-g", "--" ]
CMD         [ "/bin/bash", "/entrypoint.sh" ]
