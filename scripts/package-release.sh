
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
STAGING="$ROOT/dist/staging"
RELEASES="$ROOT/dist/releases"

TOOLS=(ffuf hash-identify nano-cli subfinder)

rm -rf "$RELEASES"
mkdir -p "$RELEASES"

for platform in "$STAGING"/*; do
    [[ -d "$platform/bin" ]] || continue

    target="${platform##*/}"
    os="${target%-*}"
    arch="${target##*-}"

    ext=""
    [[ "$os" == "windows" ]] && ext=".exe"

    complete=true

    for tool in "${TOOLS[@]}"; do
        if [[ ! -f "$platform/bin/$tool$ext" ]]; then
            complete=false
            break
        fi
    done

    if [[ "$complete" != true ]]; then
        echo "Skipping incomplete target: $target"
        continue
    fi

    echo "Packaging: $target"

    if [[ "$os" == "windows" ]]; then
        (
            cd "$platform"
            zip -qr "$RELEASES/ctfbox_${os}_${arch}.zip" bin
        )
    else
        tar -czf "$RELEASES/ctfbox_${os}_${arch}.tar.gz" \
            -C "$platform" bin
    fi
done

cd "$RELEASES"

if ! compgen -G 'ctfbox_*' > /dev/null; then
    echo "ERROR: No complete platform packages found."
    exit 1
fi

sha256sum ctfbox_* > checksums.txt

echo "Release packages:"
ls -lh
