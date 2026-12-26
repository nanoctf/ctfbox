
set shell := ["bash", "-euo", "pipefail", "-c"]

default:
    @just --list

# Verify global dependencies
check:
    command -v go
    command -v goreleaser
    command -v just
    command -v tar
    command -v zip
    command -v sha256sum

# Synchronize all applications
update-apps:
    #!/usr/bin/env bash
    set -euo pipefail

    shopt -s nullglob

    for file in build/*.just; do
        name="${file##*/}"
        name="${name%.just}"

        echo "=== Updating $name ==="
        just --justfile "$file" update
    done

# Validate all application build configurations
check-apps:
    #!/usr/bin/env bash
    set -euo pipefail

    shopt -s nullglob

    for file in build/*.just; do
        name="${file##*/}"
        name="${name%.just}"

        echo "=== Checking $name ==="
        just --justfile "$file" check
    done

# Build every application for one target
build-apps os arch:
    #!/usr/bin/env bash
    set -euo pipefail

    shopt -s nullglob

    for file in build/*.just; do
        name="${file##*/}"
        name="${name%.just}"

        echo "=== Building $name: {{os}}/{{arch}} ==="
        just --justfile "$file" build "{{os}}" "{{arch}}"
    done

# Build all configured targets for every application
build-all-apps:
    #!/usr/bin/env bash
    set -euo pipefail

    shopt -s nullglob

    for file in build/*.just; do
        name="${file##*/}"
        name="${name%.just}"

        echo "=== Building all targets: $name ==="
        just --justfile "$file" build-all
    done

# Build everything for current host
build: update-apps
    #!/usr/bin/env bash
    set -euo pipefail

    os="$(go env GOOS)"
    arch="$(go env GOARCH)"

    just build-apps "$os" "$arch"

# Build everything for all configured targets
build-all: update-apps
    just build-all-apps

# Validate all application configurations
goreleaser-check:
    just check-apps

# Package all builds
package:
    bash scripts/package.sh

# Complete CI pipeline
ci: check check-apps build-all package

install:
    bash scripts/install.sh

install-windows:
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/install.ps1

build-install: build
    bash scripts/install.sh
