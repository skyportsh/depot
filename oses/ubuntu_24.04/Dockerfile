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

# Full Ubuntu 24.04 (noble) image for servers built against Ubuntu's libraries, with tini as PID 1.
# The base image ships an "ubuntu" user with UID 1000; it is removed so "container" gets UID 1000
# like on the Debian images.
RUN         apt-get update \
                && apt-get upgrade -y \
                && apt-get install -y --no-install-recommends \
                    apt-transport-https binutils bzip2 ca-certificates cabextract curl ffmpeg g++ gcc gdb git \
                    icu-devtools init-system-helpers iproute2 libatomic1 libc++-dev libc6 libcurl3t64-gnutls \
                    libduktape207 libevent-dev libfluidsynth-dev libfontconfig1 libgcc-s1 libicu-dev libjsoncpp-dev \
                    libleveldb1d liblzo2-2 liblua5.1-0 libluajit-5.1-2 libmariadb-dev libmariadb-dev-compat \
                    libncurses6 libncursesw6 libsdl1.2debian libsdl2-2.0-0 libsqlite3-0 libsqlite3-dev libssl-dev \
                    libssl3t64 libunwind8 libzip4t64 locales net-tools netcat-traditional sqlite3 tar telnet tini \
                    tzdata unzip wget xz-utils zip zlib1g \
                && sed -i 's/^# *\(en_US.UTF-8 UTF-8\)/\1/' /etc/locale.gen \
                && locale-gen \
                && apt-get clean \
                && rm -rf /var/lib/apt/lists/* \
                && (userdel -r ubuntu 2>/dev/null || true) \
                && useradd -m -d /home/container -s /bin/bash container

USER        container
ENV         USER=container HOME=/home/container LANG=en_US.UTF-8
WORKDIR     /home/container

STOPSIGNAL  SIGINT

COPY        --chmod=755 ./entrypoint.sh /entrypoint.sh
ENTRYPOINT  [ "/usr/bin/tini", "-g", "--" ]
CMD         [ "/entrypoint.sh" ]
