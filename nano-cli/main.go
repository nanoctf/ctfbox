package main

import (
	"errors"
	"fmt"
	"os"

	"nano/internal/cli"
	"nano/internal/tools/ffuf"
)

func main() {
	if err := cli.New().Execute(); err != nil {
		fmt.Fprintln(os.Stderr, "nano:", err)

		var exitErr *ffuf.ExitCodeError
		if errors.As(err, &exitErr) {
			os.Exit(exitErr.Code)
		}
		os.Exit(1)
	}
}
