
set shell := ["bash", "-euo", "pipefail", "-c"]

update:
    #!/usr/bin/env bash
    set -euo pipefail

    repo="../Apps/subfinder"

    if [[ -n "$(git -C "$repo" status --porcelain)" ]]; then
        echo "ERROR: subfinder repository is dirty."
        exit 1
    fi

    git -C "$repo" fetch origin --tags

    tag=$(
        git -C "$repo" tag --list |
        grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' |
        sort -V |
        tail -n 1
    )

    test -n "$tag"

    echo "Selected subfinder release: $tag"
    git -C "$repo" checkout --detach "$tag"

check:
    cd ../Apps/subfinder && goreleaser check

build os arch:
    #!/usr/bin/env bash
    set -euo pipefail

    os="{{os}}"
    arch="{{arch}}"

    ext=""
    [[ "$os" == "windows" ]] && ext=".exe"

    root="$(git rev-parse --show-toplevel)"
    out="$root/dist/staging/${os}-${arch}/bin/subfinder${ext}"

    mkdir -p "$(dirname "$out")"

    cd "$root/Apps/subfinder"

    GOOS="$os" GOARCH="$arch" \
        goreleaser build \
        --clean \
        --snapshot \
        --single-target \
        --output "$out"

build-all:
    #!/usr/bin/env bash
    set -euo pipefail

    justfile="$(realpath subfinder.just)"

    targets=(
        linux/amd64 linux/386 linux/arm linux/arm64
        windows/amd64 windows/386
        darwin/amd64 darwin/arm64
    )

    for target in "${targets[@]}"; do
        IFS=/ read -r os arch <<< "$target"
        just --justfile "$justfile" build "$os" "$arch"
    done
