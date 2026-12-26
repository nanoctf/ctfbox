
set shell := ["bash", "-euo", "pipefail", "-c"]

update:
    #!/usr/bin/env bash
    set -euo pipefail

    repo="../Apps/ffuf"

    if [[ -n "$(git -C "$repo" status --porcelain)" ]]; then
        echo "ERROR: ffuf repository is dirty."
        exit 1
    fi

    #git -C "$repo" fetch origin --tags

    tag=$(
        git -C "$repo" tag --list |
        grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' |
        sort -V |
        tail -n 1
    )

    test -n "$tag"

    echo "Selected ffuf release: $tag"
    git -C "$repo" checkout --detach "$tag"

check:
    cd ../Apps/ffuf && goreleaser check


build os arch:
    #!/usr/bin/env bash
    set -euo pipefail

    os="{{os}}"
    arch="{{arch}}"

    ext=""
    [[ "$os" == "windows" ]] && ext=".exe"

    root="$(git rev-parse --show-toplevel)"
    out="$root/dist/staging/${os}-${arch}/bin/ffuf${ext}"

    mkdir -p "$(dirname "$out")"

    cd "$root/Apps/ffuf"

    GOOS="$os" GOARCH="$arch" \
        goreleaser build \
        --clean \
        --snapshot \
        --single-target \
        --output "$out"


build-all:
    #!/usr/bin/env bash
    set -euo pipefail

    targets=(
        linux/amd64 linux/arm64 linux/arm linux/386
        windows/amd64 windows/arm64 windows/386
        darwin/amd64 darwin/arm64
        freebsd/amd64 freebsd/arm freebsd/386
        openbsd/amd64 openbsd/arm64 openbsd/arm openbsd/386
    )

    for target in "${targets[@]}"; do
        IFS=/ read -r os arch <<< "$target"
        just --justfile ffuf.just build "$os" "$arch"
    done
