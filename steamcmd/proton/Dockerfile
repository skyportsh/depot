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

FROM        --platform=$TARGETOS/$TARGETARCH debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

LABEL       author="Skyport" maintainer="container@skyport"

LABEL       org.opencontainers.image.authors="container@skyport"
LABEL       org.opencontainers.image.source="https://github.com/skyportsh/depot"
LABEL       org.opencontainers.image.licenses=MIT

ENV         DEBIAN_FRONTEND=noninteractive

# GE-Proton (Windows game servers through Proton), winetricks and protontricks. Unlike upstream,
# which takes whatever GE-Proton release is newest at build time, the release is pinned and
# verified against its published SHA-512; bump both together.
ARG         GE_PROTON_VERSION=GE-Proton11-16
ARG         GE_PROTON_SHA512=ea6d7c8b0f9f1bda56d89887674491cdf23f197b23be6c559e932469c47216dd321ca2bc7d12d4f63bc985e2e9b390464749bbb421b7d30026fa4b8fda264822
# winetricks has no published checksum: pinned to a release tag and the SHA-256 of that file.
ARG         WINETRICKS_VERSION=20260125
ARG         WINETRICKS_SHA256=431f82fc74000e6c864409f1d8fb495d696c03928808e3e8acffc45179312a7b

RUN         dpkg --add-architecture i386 \
                && apt-get update \
                && apt-get upgrade -y \
                && apt-get install -y --no-install-recommends \
                    ca-certificates curl wget iproute2 gnupg2 libntlm0 winbind xvfb xauth libncurses-dev:i386 \
                    libncurses6 dbus libgdiplus lib32gcc-s1 alsa-tools libpulse0 pulseaudio libpulse-dev \
                    libasound2t64 libao-common gnutls-bin gnupg locales numactl cabextract python3 python3-pip \
                    python3-setuptools tini file pipx tzdata \
                && rm -rf /var/lib/apt/lists/* \
                && useradd -d /home/container -m container

RUN         curl -fsSL -o /tmp/proton.tar.gz \
                    "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/${GE_PROTON_VERSION}/${GE_PROTON_VERSION}-x86_64.tar.gz" \
                && echo "${GE_PROTON_SHA512}  /tmp/proton.tar.gz" | sha512sum -c - \
                && tar -xzf /tmp/proton.tar.gz -C /usr/local/bin/ --strip-components=1 \
                && rm -f /tmp/proton.tar.gz \
                && curl -fsSL -o /usr/sbin/winetricks \
                    "https://raw.githubusercontent.com/Winetricks/winetricks/${WINETRICKS_VERSION}/src/winetricks" \
                && echo "${WINETRICKS_SHA256}  /usr/sbin/winetricks" | sha256sum -c - \
                && chmod 755 /usr/sbin/winetricks \
                && rm -f /etc/machine-id /var/lib/dbus/machine-id \
                && dbus-uuidgen --ensure=/etc/machine-id \
                && dbus-uuidgen --ensure \
                && PIPX_HOME=/opt/pipx PIPX_BIN_DIR=/usr/local/bin pipx install protontricks

# gorcon/rcon-cli publishes only MD5 sums (checksum.txt); the SHA-256 of that verified release asset is pinned here.
RUN         curl -fsSL -o /tmp/rcon.tar.gz https://github.com/gorcon/rcon-cli/releases/download/v0.10.3/rcon-0.10.3-amd64_linux.tar.gz \
                && echo "6962a641ebf9a5957bd0cda1b8acf3e34a23686ae709f6c6a14ac3898521a5cc  /tmp/rcon.tar.gz" | sha256sum -c - \
                && tar -xzf /tmp/rcon.tar.gz -C /tmp \
                && install -m 755 /tmp/rcon-0.10.3-amd64_linux/rcon /usr/local/bin/rcon \
                && rm -rf /tmp/rcon.tar.gz /tmp/rcon-0.10.3-amd64_linux

USER        container
ENV         USER=container HOME=/home/container
ENV         PROTON_AUTO_XVFB=1 PROTON_USE_XALIA=0
WORKDIR     /home/container

STOPSIGNAL  SIGINT

COPY        --chmod=755 ./entrypoint.sh /entrypoint.sh
ENTRYPOINT  [ "/usr/bin/tini", "-g", "--" ]
CMD         [ "/entrypoint.sh" ]
