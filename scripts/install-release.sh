
#!/usr/bin/env bash
set -euo pipefail

REPO="nanoctf/ctfbox"
CHANNEL="${1:-stable}"

INSTALL_ROOT="${CTFBOX_INSTALL_DIR:-$HOME/.local/share/ctfbox}"
INSTALL_DIR="$INSTALL_ROOT/nano-cli"
APPS_DIR="$INSTALL_DIR/Apps"

TOOLS=(nan ffuf hash-identify subfinder httpx)

# Validate channel
case "$CHANNEL" in
    stable|beta) ;;
    *)
        echo "Usage: $0 [stable|beta]"
        exit 1
        ;;
esac

# Dependencies
for cmd in curl awk sed tar grep head install; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "Missing dependency: $cmd"
        exit 1
    }
done

# Detect operating system
os="$(uname -s | tr '[:upper:]' '[:lower:]')"

case "$os" in
    linux|darwin) ;;
    *)
        echo "Unsupported OS: $os"
        exit 1
        ;;
esac

# Detect architecture
arch="$(uname -m)"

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

# Select release
echo "Checking latest $CHANNEL release..."

if [[ "$CHANNEL" == "stable" ]]; then
    release_url="https://api.github.com/repos/$REPO/releases/latest"
else
    release_url="https://api.github.com/repos/$REPO/releases?per_page=100"
fi

release_json="$(curl -fsSL \
    -H "Accept: application/vnd.github+json" \
    -H "User-Agent: CTFBOX-Installer" \
    "$release_url")"

if [[ "$CHANNEL" == "stable" ]]; then
    tag="$(
        printf '%s\n' "$release_json" |
        tr '\n' ' ' |
        sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p'
    )"
else
    # Extract each release object, retaining only prereleases.
    tag="$(
        printf '%s\n' "$release_json" |
        awk '
        BEGIN { RS="\\},[[:space:]]*\\{"; FS="\n" }

        /"prerelease"[[:space:]]*:[[:space:]]*true/ {
            obj = $0
            if (match(obj, /"tag_name"[[:space:]]*:[[:space:]]*"[^"]+"/)) {
                value = substr(obj, RSTART, RLENGTH)
                sub(/^.*:[[:space:]]*"/, "", value)
                sub(/"$/, "", value)
                tag = value
            }
        }

        END { print tag }
        '
    )"
fi

[[ -n "$tag" ]] || {
    echo "No $CHANNEL release found."
    exit 1
}

echo "Selected release: $tag"

# Download release
archive="ctfbox_${os}_${arch}.tar.gz"
base="https://github.com/$REPO/releases/download/$tag"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading $archive..."

curl -fsSL "$base/$archive" -o "$tmp/$archive"
curl -fsSL "$base/checksums.txt" -o "$tmp/checksums.txt"

# Verify checksum
expected="$(
    awk -v file="$archive" '
        $2 == file || $2 == "*" file {
            print $1
            exit
        }
    ' "$tmp/checksums.txt"
)"

[[ -n "$expected" ]] || {
    echo "Archive missing from checksums."
    exit 1
}

if command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "$tmp/$archive" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 256 "$tmp/$archive" | awk '{print $1}')"
else
    echo "Missing sha256sum or shasum."
    exit 1
fi

[[ "$actual" == "$expected" ]] || {
    echo "SHA-256 verification failed."
    exit 1
}

echo "Checksum verified."

# Extract archive
tar -xzf "$tmp/$archive" -C "$tmp"

binary_dir="$tmp/bin"

# Validate every binary before installation
for tool in "${TOOLS[@]}"; do
    [[ -f "$binary_dir/$tool" ]] || {
        echo "Missing binary: $tool"
        exit 1
    }
done

# Install binaries
mkdir -p "$INSTALL_DIR" "$APPS_DIR"

install -m 755 "$binary_dir/nan" "$INSTALL_DIR/nan"

for tool in ffuf hash-identify subfinder httpx; do
    install -m 755 "$binary_dir/$tool" "$APPS_DIR/$tool"
done

# Resolve login shell profile
if [[ -n "${CTFBOX_SHELL_PROFILE:-}" ]]; then
    profile="$CTFBOX_SHELL_PROFILE"
else
    login_shell="${SHELL:-/bin/bash}"
    shell_name="${login_shell##*/}"

    case "$shell_name" in
        zsh)
            if [[ "$os" == "darwin" ]]; then
                profile="$HOME/.zprofile"
            else
                profile="$HOME/.zshrc"
            fi
            ;;
        bash)
            if [[ "$os" == "darwin" ]]; then
                profile="$HOME/.bash_profile"
            else
                profile="$HOME/.bashrc"
            fi
            ;;
        *)
            profile="$HOME/.profile"
            ;;
    esac
fi

# Expand home shorthand
case "$profile" in
    "~/"*) profile="$HOME/${profile#\~/}" ;;
esac

mkdir -p "$(dirname "$profile")"
touch "$profile"

# Add both directories to PATH
printf -v install_dir_q '%q' "$INSTALL_DIR"
printf -v apps_dir_q '%q' "$APPS_DIR"

path_line="export PATH=${install_dir_q}:${apps_dir_q}:\$PATH"

if ! grep -Fqx "$path_line" "$profile"; then
    printf '\n%s\n' "$path_line" >> "$profile"
fi

# Update current process PATH
export PATH="$INSTALL_DIR:$APPS_DIR:$PATH"

# Installation summary
echo
echo "===================================="
echo "       CTFBOX INSTALL COMPLETE"
echo "===================================="
echo
echo "Version: $tag"
echo "Channel: $CHANNEL"
echo
echo "CLI:     $INSTALL_DIR"
echo "Apps:    $APPS_DIR"
echo "Profile: $profile"
echo
echo "Installed:"
printf '  %s\n' "${TOOLS[@]}"
echo
echo "Restart your terminal or run:"
echo "source \"$profile\""
echo

nan --help
