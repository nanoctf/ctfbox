# CTFBOX

A cross-platform collection of command-line tools for CTFs, security research, and related workflows.

## Included tools

| Tool | Description |
|---|---|
| `nan` | CTFBOX command-line interface |
| `ffuf` | Web fuzzer |
| `hash-identify` | Hash identification |
| `subfinder` | Subdomain discovery |
| `httpx` | HTTP probing and web service discovery |

## Installation

### Linux / macOS

**Stable**
```bash
curl -fsSL https://raw.githubusercontent.com/nanoctf/ctfbox/refs/heads/main/scripts/install-release.sh | bash
```

**Beta**
```bash
curl -fsSL https://raw.githubusercontent.com/nanoctf/ctfbox/refs/heads/main/scripts/install-release.sh | bash -s -- beta
```

### Windows

**Stable**
```powershell
irm https://raw.githubusercontent.com/nanoctf/ctfbox/refs/heads/main/scripts/install-release.ps1 | iex
```

**Beta**
```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/nanoctf/ctfbox/refs/heads/main/scripts/install-release.ps1))) beta
```

## Installation layout

Linux / macOS:
```text
~/.local/share/ctfbox/
└── nano-cli/
    ├── nan
    └── Apps/
        ├── ffuf
        ├── hash-identify
        ├── subfinder
        └── httpx
```

Windows:
```text
%LOCALAPPDATA%\CTFBOX\
└── nano-cli\
    ├── nan.exe
    └── Apps\
        ├── ffuf.exe
        ├── hash-identify.exe
        ├── subfinder.exe
        └── httpx.exe
```

The installer adds both `nano-cli` and `nano-cli/Apps` to the user's PATH.

## Usage

Run the main CLI:

```bash
nan --help
```

Run individual tools directly:

```bash
ffuf -h
hash-identify --help
subfinder -h
httpx -h
```

You can also invoke integrated commands through `nan` where supported:

```bash
nan ffuf --help
nan subfinder --help
nan httpx --help
```

## Custom installation directory

Linux / macOS:

```bash
CTFBOX_INSTALL_DIR="$HOME/tools" \
curl -fsSL https://raw.githubusercontent.com/nanoctf/ctfbox/refs/heads/main/scripts/install-release.sh | bash
```

To customize the shell profile, set `CTFBOX_SHELL_PROFILE` when running the installer.

## Building from source

Requirements:
- Go
- [Just](https://github.com/casey/just)
- Git
- GoReleaser
- ZIP utilities where required

Clone the repository:

```bash
git clone --recurse-submodules https://github.com/nanoctf/ctfbox.git
cd ctfbox
```

Build the applications:

```bash
just build-all-apps
```

Build all targets and package releases using the repository's release workflow.

## Releases

Download stable and beta builds from:

https://github.com/nanoctf/ctfbox/releases

Release archives include SHA-256 checksums. The installers verify the downloaded archive before installation.

## License

See the repository's LICENSE file.