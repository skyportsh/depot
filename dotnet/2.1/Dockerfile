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

ARG         TARGETARCH
ARG         DOTNET_CHANNEL=2.1
ENV         DEBIAN_FRONTEND=noninteractive

# The newest SDK of the channel, from Microsoft's release metadata, verified against its published SHA-512.
USER        root
RUN         set -eux \
                && apt-get update \
                && apt-get install -y --no-install-recommends ca-certificates curl jq iproute2 libgdiplus tzdata \
                    libicu72 libssl3 zlib1g libstdc++6 libgcc-s1 \
                && case "${TARGETARCH}" in \
                    amd64) rid=linux-x64 ;; \
                    arm64) rid=linux-arm64 ;; \
                    *) echo "unsupported architecture ${TARGETARCH}"; exit 1 ;; \
                esac \
                && meta="$(curl -fsSL "https://builds.dotnet.microsoft.com/dotnet/release-metadata/${DOTNET_CHANNEL}/releases.json")" \
                && sdk="$(echo "${meta}" | jq -r '."latest-sdk"')" \
                && file="$(echo "${meta}" | jq -c --arg v "${sdk}" --arg rid "${rid}" \
                    '[.releases[] | (.sdks // [.sdk])[] | select(. != null and .version == $v) | .files[] | select(.rid == $rid and (.name | endswith(".tar.gz")))][0]')" \
                && url="$(echo "${file}" | jq -r '.url // empty')" \
                && hash="$(echo "${file}" | jq -r '.hash // empty')" \
                && case "${url}" in https://*) ;; *) echo "no SDK download for ${sdk} ${rid}"; exit 1 ;; esac \
                && curl -fsSL -o /tmp/dotnet.tar.gz "${url}" \
                && echo "${hash}  /tmp/dotnet.tar.gz" | sha512sum -c - \
                && mkdir -p /usr/share/dotnet \
                && tar -xzf /tmp/dotnet.tar.gz -C /usr/share/dotnet \
                && rm -f /tmp/dotnet.tar.gz \
                && ln -s /usr/share/dotnet/dotnet /usr/bin/dotnet \
                && rm -rf /var/lib/apt/lists/*

ENV         DOTNET_ROOT=/usr/share/dotnet DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
# .NET Core 2.1 only probes ICU versions older than Debian 12's libicu72: run in invariant mode.
ENV         DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container
ENV         YOLK_EOL_NAG_WARNING=1

COPY        ./entrypoint.sh /entrypoint.sh
CMD         [ "/bin/bash", "/entrypoint.sh" ]
