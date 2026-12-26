
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="${HOME}/.local/bin"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"

case "$OS" in
    linux|darwin|freebsd) ;;
    *)
        echo "Unsupported OS: $OS"
        exit 1
        ;;
esac

case "$ARCH" in
    x86_64|amd64) ARCH=amd64 ;;
    aarch64|arm64) ARCH=arm64 ;;
    i386|i486|i586|i686) ARCH=386 ;;
    armv*) ARCH=arm ;;
    *)
        echo "Unsupported architecture: $ARCH"
        exit 1
        ;;
esac

SOURCE="$ROOT/dist/staging/${OS}-${ARCH}/bin"

if [[ ! -d "$SOURCE" ]]; then
    echo "Build not found: $SOURCE"
    exit 1
fi

mkdir -p "$BIN_DIR"

count=0

for binary in "$SOURCE"/*; do
    [[ -f "$binary" ]] || continue

    name="$(basename "$binary")"
    install -m 755 "$binary" "$BIN_DIR/$name"

    echo "Installed: $name"
    ((count+=1))
done

if (( count == 0 )); then
    echo "No binaries found."
    exit 1
fi

# Configure PATH for the user's shell.
add_path() {
    local file="$1"
    local marker="# CTFBOX PATH"

    touch "$file"

    if ! grep -Fq "$marker" "$file"; then
        cat >> "$file" <<'EOF'

# CTFBOX PATH
export PATH="$HOME/.local/bin:$PATH"
EOF
    fi
}

case "${SHELL##*/}" in
    bash)
        add_path "$HOME/.bashrc"
        ;;
    zsh)
        add_path "$HOME/.zshrc"
        ;;
    fish)
        mkdir -p "$HOME/.config/fish"
        if ! grep -Fq 'CTFBOX PATH' "$HOME/.config/fish/config.fish" 2>/dev/null; then
            cat >> "$HOME/.config/fish/config.fish" <<'EOF'

# CTFBOX PATH
fish_add_path "$HOME/.local/bin"
EOF
        fi
        ;;
    *)
        add_path "$HOME/.profile"
        ;;
esac

echo
echo "Installed $count binaries."
echo "Location: $BIN_DIR"
echo "Restart your terminal to update PATH."
