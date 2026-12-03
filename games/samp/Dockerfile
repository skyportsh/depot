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

FROM        --platform=$TARGETOS/$TARGETARCH debian:bookworm-slim@sha256:e67eeead736ff7bbe258ef088bff683635c561b1fcfefad0806c1df4ab49ce0e

LABEL       author="Skyport" maintainer="container@skyport"

LABEL       org.opencontainers.image.authors="container@skyport"
LABEL       org.opencontainers.image.source="https://github.com/skyportsh/depot"
LABEL       org.opencontainers.image.licenses=MIT

ENV         DEBIAN_FRONTEND=noninteractive

RUN         dpkg --add-architecture i386 \
                && apt-get update \
                && apt-get upgrade -y \
                && apt-get install -y --no-install-recommends libatomic1 libstdc++6 lib32stdc++6 tar curl iproute2 \
                    openssl fontconfig dirmngr ca-certificates dnsutils tzdata zip tini \
                    libtbb12:i386 libtbb-dev:i386 libicu-dev:i386 libatomic1:i386 \
                && rm -rf /var/lib/apt/lists/* \
                && mkdir -p /run/systemd && echo 'docker' > /run/systemd/container \
                && useradd -m -d /home/container -s /bin/bash container

# Legacy servers still link against OpenSSL 1.1 (i386); pinned Ubuntu package, verified by SHA-256.
ARG         LIBSSL11_SHA256=f1ee8a066828837344400c3c0dd3ac78adace04d3197c245532fbd2b0efa749b
RUN         if [ "$(uname -m)" = "x86_64" ]; then \
                cd /tmp \
                && curl -fsSL -o libssl1.1.deb "https://archive.ubuntu.com/ubuntu/pool/main/o/openssl/libssl1.1_1.1.0g-2ubuntu4_i386.deb" \
                && echo "${LIBSSL11_SHA256}  libssl1.1.deb" | sha256sum -c - \
                && dpkg -i libssl1.1.deb \
                && rm -f libssl1.1.deb; \
            fi

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL  SIGINT

COPY        --chown=container:container ./entrypoint.sh /entrypoint.sh
RUN         chmod +x /entrypoint.sh
ENTRYPOINT  [ "/usr/bin/tini", "-g", "--" ]
CMD         [ "/entrypoint.sh" ]
