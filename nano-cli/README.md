# nano

A CLI-first, modular Go toolbox. Cobra handles command routing. Each tool owns
its command implementation and static metadata.

## Requirements

- Go 1.23+
- `ffuf` installed and available on `PATH` to use `nano ffuf`

## Build

```sh
go mod tidy
go build -o nano .
```

## Commands

```sh
./nano help
./nano ffuf -u https://example.com/FUZZ -w words.txt
./nano ffuf help
./nano inspect help
./nano convert help
```

`nano ffuf` forwards arguments directly to the `ffuf` executable. Its stdin,
stdout, stderr, environment and exit status are preserved.

Both `inspect` and `convert` are now implemented:

- `nano inspect <target>` — runs `exiftool <target>` and prints its full metadata report.
- `nano convert <file> [from <input-format>] to <output-format>` — converts files between formats (skeleton, ready for engine).

## Adding a tool

1. Create `internal/tools/<tool>/metadata.go` with `Name`, `Description`
   and `HelpText` constants.
2. Create `internal/tools/<tool>/command.go` with `NewCommand() *cobra.Command`.
3. Import the package and add one `Tool` entry to `internal/cli/registry.go`.

No changes to `main.go` or existing tool packages are needed. The project is
CLI-first; Bubble Tea is intentionally not part of the command architecture.
It can be added later as a separate optional interface if needed.
