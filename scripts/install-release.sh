
#!/usr/bin/env bash
set -euo pipefail

REPO="nanoctf/ctfbox"
CHANNEL="${1:-stable}"
INSTALL_DIR="${CTFBOX_INSTALL_DIR:-$HOME/.local/bin}"

case "$CHANNEL" in
    stable|beta) ;;
    *)
        echo "Usage: $0 [stable|beta]"
        exit 1
        ;;
esac

command -v curl >/dev/null || {
    echo "curl is required."
    exit 1
}
command -v jq >/dev/null || {
    echo "jq is required. Install jq and retry."
    exit 1
}

os="$(uname -s | tr '[:upper:]' '[:lower:]')"
arch="$(uname -m)"

case "$os" in
    linux) os="linux" ;;
    darwin) os="darwin" ;;
    *)
        echo "Unsupported OS: $os"
        exit 1
        ;;
esac

case "$arch" in
    x86_64|amd64) arch="amd64" ;;
    i386|i686) arch="386" ;;
    aarch64|arm64) arch="arm64" ;;
    armv7l|armv6l) arch="arm" ;;
    *)
        echo "Unsupported architecture: $arch"
        exit 1
        ;;
esac

if [[ "$CHANNEL" == "stable" ]]; then
    release="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest")"
else
    releases="$(curl -fsSL "https://api.github.com/repos/$REPO/releases?per_page=100")"
    release="$(jq -c '[.[] | select(.prerelease == true)] | sort_by(.published_at) | last // empty' <<< "$releases")"
fi

tag="$(jq -r '.tag_name // empty' <<< "$release")"
[[ -n "$tag" ]] || {
    echo "No $CHANNEL release found."
    exit 1
}

archive="ctfbox_${os}_${arch}.tar.gz"
base="https://github.com/$REPO/releases/download/$tag"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading CTFBOX $tag for $os/$arch..."

curl -fsSL "$base/$archive" -o "$tmp/$archive"
curl -fsSL "$base/checksums.txt" -o "$tmp/checksums.txt"

expected="$(awk -v f="$archive" '$2 == f {print $1}' "$tmp/checksums.txt")"
[[ -n "$expected" ]] || {
    echo "Archive missing from checksums."
    exit 1
}

if command -v sha256sum >/dev/null; then
    actual="$(sha256sum "$tmp/$archive" | awk '{print $1}')"
else
    actual="$(shasum -a 256 "$tmp/$archive" | awk '{print $1}')"
fi

[[ "$actual" == "$expected" ]] || {
    echo "SHA-256 verification failed."
    exit 1
}

mkdir -p "$INSTALL_DIR"
tar -xzf "$tmp/$archive" -C "$tmp"

for tool in nan ffuf hash-identify subfinder httpx; do
    [[ -f "$tmp/bin/$tool" ]] || {
        echo "Missing binary: $tool"
        exit 1
    }
    install -m 755 "$tmp/bin/$tool" "$INSTALL_DIR/$tool"
done

export PATH="$INSTALL_DIR:$PATH"

profile="$HOME/.profile"
[[ "$os" == "darwin" ]] && profile="$HOME/.zprofile"

touch "$profile"
grep -Fqx 'export PATH="$HOME/.local/bin:$PATH"' "$profile" ||
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$profile"

echo
echo "Installed CTFBOX $tag into $INSTALL_DIR"
echo "Restart your shell or run:"
echo "export PATH=\"$INSTALL_DIR:\$PATH\""
echo
nan --help
