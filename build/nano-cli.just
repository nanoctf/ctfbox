set shell := ["bash", "-euo", "pipefail", "-c"]

update:
    @:

check:
    cd ../nano-cli && goreleaser check

build os arch:
    #!/usr/bin/env bash
    set -euo pipefail

    os="{{os}}"
    arch="{{arch}}"

    ext=""
    [[ "$os" == "windows" ]] && ext=".exe"

    root="$(git rev-parse --show-toplevel)"
    out="$root/dist/staging/${os}-${arch}/bin/nan${ext}"

    mkdir -p "$(dirname "$out")"

    cd "$root/nano-cli"

    GOOS="$os" GOARCH="$arch" \
        goreleaser build \
        --snapshot \
        --clean \
        --single-target \
        --output "$out"

build-all:
    #!/usr/bin/env bash
    set -euo pipefail

    justfile="$(realpath nano-cli.just)"

    while IFS=/ read -r os arch; do
        just --justfile "$justfile" build "$os" "$arch"
    done < <(go tool dist list)