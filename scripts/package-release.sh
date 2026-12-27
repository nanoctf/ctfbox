
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
STAGING="$ROOT/dist/staging"
RELEASES="$ROOT/dist/releases"

TOOLS=(ffuf hash-identify nan subfinder httpx)

mkdir -p "$RELEASES"

# Remove only previously generated release archives.
rm -f "$RELEASES"/ctfbox_*.tar.gz
rm -f "$RELEASES"/ctfbox_*.zip
rm -f "$RELEASES"/checksums.txt

for platform in "$STAGING"/*; do
    [[ -d "$platform/bin" ]] || continue

    target="${platform##*/}"
    os="${target%-*}"
    arch="${target##*-}"

    # Only package Linux, Windows and macOS.
    case "$os" in
        linux|windows|darwin) ;;
        *) continue ;;
    esac

    ext=""
    [[ "$os" == "windows" ]] && ext=".exe"

    complete=true

    for tool in "${TOOLS[@]}"; do
        if [[ ! -f "$platform/bin/$tool$ext" ]]; then
            echo "Skipping $target: missing $tool$ext"
            complete=false
            break
        fi
    done

    if [[ "$complete" != true ]]; then
        continue
    fi

    echo "Packaging $target"

    if [[ "$os" == "windows" ]]; then
        (cd "$platform" && zip -qr \
            "$RELEASES/ctfbox_${os}_${arch}.zip" bin)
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
ls -lh ctfbox_*
