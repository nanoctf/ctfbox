package httpx

import (
    "os"
    "os/exec"

    "github.com/spf13/cobra"
)

const (
    Name        = "httpx"
    Description = "HTTP probing and web service discovery"
)

func NewCommand() *cobra.Command {
    return &cobra.Command{
        Use:   "httpx",
        Short: Description,
        Args:  cobra.ArbitraryArgs,
        RunE: func(cmd *cobra.Command, args []string) error {
            bin, err := exec.LookPath("httpx")
            if err != nil {
                return err
            }

            c := exec.CommandContext(cmd.Context(), bin, args...)
            c.Stdin = os.Stdin
            c.Stdout = os.Stdout
            c.Stderr = os.Stderr

            return c.Run()
        },
    }
}