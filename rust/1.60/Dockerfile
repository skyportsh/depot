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

ARG         BASE_IMAGE=ghcr.io/skyportsh/images:debian
FROM        --platform=$TARGETOS/$TARGETARCH ${BASE_IMAGE}

LABEL       author="Skyport" maintainer="container@skyport"

LABEL       org.opencontainers.image.authors="container@skyport"
LABEL       org.opencontainers.image.source="https://github.com/skyportsh/depot"
LABEL       org.opencontainers.image.licenses=MIT

ARG         TARGETARCH
ARG         RUST_TOOLCHAIN=1.60.0
ENV         DEBIAN_FRONTEND=noninteractive
ENV         RUSTUP_HOME=/usr/local/rustup PATH=/usr/local/cargo/bin:$PATH

# rustup-init is verified against its published SHA-256; rustup verifies the toolchain it installs.
USER        root
RUN         set -eux \
                && apt-get update \
                && apt-get install -y --no-install-recommends ca-certificates curl gcc libc6-dev pkg-config libssl-dev \
                    git dnsutils iproute2 ffmpeg tzdata \
                && case "${TARGETARCH}" in \
                    amd64) triple=x86_64-unknown-linux-gnu ;; \
                    arm64) triple=aarch64-unknown-linux-gnu ;; \
                    *) echo "unsupported architecture ${TARGETARCH}"; exit 1 ;; \
                esac \
                && curl -fsSL -o /tmp/rustup-init "https://static.rust-lang.org/rustup/dist/${triple}/rustup-init" \
                && echo "$(curl -fsSL "https://static.rust-lang.org/rustup/dist/${triple}/rustup-init.sha256" | awk '{print $1}')  /tmp/rustup-init" | sha256sum -c - \
                && chmod +x /tmp/rustup-init \
                && CARGO_HOME=/usr/local/cargo /tmp/rustup-init -y --no-modify-path --profile minimal --default-toolchain "${RUST_TOOLCHAIN}" \
                && rm -f /tmp/rustup-init \
                && chmod -R a+rX /usr/local/rustup /usr/local/cargo \
                && rm -rf /var/lib/apt/lists/*

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container
ENV         CARGO_HOME=/home/container/.cargo
ENV         YOLK_EOL_NAG_WARNING=1

COPY        ./entrypoint.sh /entrypoint.sh
CMD         [ "/bin/bash", "/entrypoint.sh" ]
