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

RUN GOCACHE=/root/.cache/go-build GOMODCACHE=/go/pkg/mod \
    go install github.com/wailsapp/wails/v2/cmd/wails@v2.17.1

ENV PATH="/go/bin:${PATH}"

WORKDIR /src

ENTRYPOINT ["sh", "-c", "make build && install -D -m 0755 build/bin/sliver-gui /build/sliver-gui"]
