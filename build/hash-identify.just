set shell := ["bash", "-euo", "pipefail", "-c"]

update:
    @:

check:
    cd ../Apps/hash-identify && goreleaser check

build os arch:
    #!/usr/bin/env bash
    set -euo pipefail

    os="{{os}}"
    arch="{{arch}}"

    ext=""
    [[ "$os" == "windows" ]] && ext=".exe"

    root="$(git rev-parse --show-toplevel)"
    out="$root/dist/staging/${os}-${arch}/bin/hash-identify${ext}"

    mkdir -p "$(dirname "$out")"

    cd "$root/Apps/hash-identify"

    GOOS="$os" GOARCH="$arch" \
        goreleaser build \
        --clean \
        --snapshot \
        --single-target \
        --output "$out"

build-all:
    #!/usr/bin/env bash
    set -euo pipefail

    justfile="$(realpath hash-identify.just)"

    targets=(
        linux/amd64 linux/386 linux/arm linux/arm64
        windows/amd64 windows/386 windows/arm64
        darwin/amd64 darwin/arm64
        freebsd/amd64 freebsd/386 freebsd/arm
        openbsd/amd64 openbsd/386 openbsd/arm openbsd/arm64
    )

    for target in "${targets[@]}"; do
        IFS=/ read -r os arch <<< "$target"
        just --justfile "$justfile" build "$os" "$arch"
    done