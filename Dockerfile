FROM golang:1.27.4-bookworm

ENV DEBIAN_FRONTEND=noninteractive \
    HOME=/tmp \
    GOPROXY=https://proxy.golang.org|direct \
    GOCACHE=/tmp/go-build-cache \
    GOMODCACHE=/tmp/go-module-cache

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    git \
    libgtk-3-dev \
    libwebkit2gtk-4.1-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Keep the CLI modern enough to compile with the pinned Go toolchain. The app's
# Wails runtime remains pinned independently by go.mod.
RUN GOCACHE=/root/.cache/go-build GOMODCACHE=/go/pkg/mod \
    go install github.com/wailsapp/wails/v2/cmd/wails@v2.17.1

ENV PATH="/go/bin:${PATH}"

# Non-root build user (matches the default UID/GID 1000 on most Linux hosts).
RUN groupadd --gid 1000 builder \
    && useradd --uid 1000 --gid 1000 --home-dir /tmp --shell /bin/sh builder \
    && mkdir -p /tmp/go-build-cache /tmp/go-module-cache \
    && chmod 1777 /tmp/go-build-cache /tmp/go-module-cache

USER 1000

WORKDIR /src

ENTRYPOINT ["sh", "-c", "make build && install -D -m 0755 build/bin/sliver-gui /build/sliver-gui"]
