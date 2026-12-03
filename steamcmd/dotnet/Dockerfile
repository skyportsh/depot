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

# SteamCMD game servers that need .NET (8.0 and 10.0 LTS SDKs + ASP.NET Core runtimes) from
# Microsoft's signed apt repository. Upstream ships the end-of-life .NET 7 alongside 8.
RUN         dpkg --add-architecture i386 \
                && apt-get update \
                && apt-get upgrade -y \
                && apt-get install -y --no-install-recommends \
                    ca-certificates gnupg tar curl wget git gcc g++ lib32gcc-s1 libgcc1 libcurl4-gnutls-dev:i386 \
                    libssl-dev:i386 libcurl4:i386 lib32tinfo6 libtinfo6:i386 lib32z1 lib32stdc++6 libncurses5:i386 \
                    libcurl3-gnutls:i386 libsdl2-2.0-0:i386 iproute2 gdb libsdl1.2debian libfontconfig1 telnet \
                    net-tools netcat-traditional tzdata libstdc++6 libstdc++6:i386 libc6:i386 psmisc libgdiplus \
                    libcurl4 libpangocairo-1.0-0 libnss3 libxi6 libxcursor1 libxss1 libxcomposite1 libasound2 \
                    libxdamage1 libxtst6 libatk1.0-0 libxrandr2 xvfb mesa-utils python3 python3-dev python3-pip \
                    sqlite3 tini \
                && curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor -o /usr/share/keyrings/microsoft.gpg \
                && echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/debian/12/prod bookworm main" \
                    > /etc/apt/sources.list.d/microsoft-prod.list \
                && apt-get update \
                && apt-get install -y --no-install-recommends \
                    dotnet-sdk-8.0 aspnetcore-runtime-8.0 dotnet-sdk-10.0 aspnetcore-runtime-10.0 \
                && rm -rf /var/lib/apt/lists/* \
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
