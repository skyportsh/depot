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

FROM        --platform=$TARGETOS/$TARGETARCH ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391

LABEL       author="Skyport" maintainer="container@skyport"

LABEL       org.opencontainers.image.authors="container@skyport"
LABEL       org.opencontainers.image.source="https://github.com/skyportsh/depot"
LABEL       org.opencontainers.image.licenses=MIT

ENV         DEBIAN_FRONTEND=noninteractive

# SteamCMD game servers on Ubuntu 24.04 (noble). Unlike upstream, the server runs as the
# non-root "container" user (the base image's "ubuntu" user, UID 1000, is removed first).
RUN         dpkg --add-architecture i386 \
                && apt-get update \
                && apt-get upgrade -y \
                && apt-get install -y --no-install-recommends \
                    ca-certificates curl faketime g++ gdb gcc gettext-base iproute2 lib32gcc-s1 lib32stdc++6 \
                    lib32tinfo6 lib32z1 libcurl4 libfontconfig1 libncursesw6 libnss-wrapper libssl-dev libssl3 \
                    libstdc++6 libtbb12 libtinfo6 libc++-dev libc6 libc6-i386 net-tools netcat-traditional \
                    readline-common tar telnet tini tzdata xvfb libsdl1.2debian \
                    libcurl3-gnutls:i386 libcurl4:i386 libcurl4-gnutls-dev:i386 libncurses6:i386 libsdl2-2.0-0:i386 \
                    libssl-dev:i386 libssl3:i386 libstdc++6:i386 libtinfo6:i386 zlib1g:i386 \
                && rm -rf /var/lib/apt/lists/* \
                && (userdel -r ubuntu 2>/dev/null || true) \
                && useradd -m -d /home/container container

# gorcon/rcon-cli publishes only MD5 sums (checksum.txt); the SHA-256 of that verified release asset is pinned here.
RUN         curl -fsSL -o /tmp/rcon.tar.gz https://github.com/gorcon/rcon-cli/releases/download/v0.10.3/rcon-0.10.3-amd64_linux.tar.gz \
                && echo "6962a641ebf9a5957bd0cda1b8acf3e34a23686ae709f6c6a14ac3898521a5cc  /tmp/rcon.tar.gz" | sha256sum -c - \
                && tar -xzf /tmp/rcon.tar.gz -C /tmp \
                && install -m 755 /tmp/rcon-0.10.3-amd64_linux/rcon /usr/local/bin/rcon \
                && rm -rf /tmp/rcon.tar.gz /tmp/rcon-0.10.3-amd64_linux

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL  SIGINT

COPY        --chmod=755 ./entrypoint.sh /entrypoint.sh
ENTRYPOINT  [ "/usr/bin/tini", "-g", "--" ]
CMD         [ "/entrypoint.sh" ]
