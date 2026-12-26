package subfinder

import (
	"os"
	"os/exec"

	"github.com/spf13/cobra"
)

const (
	Name        = "subfinder"
	Description = "Passive subdomain enumeration"
)

func NewCommand() *cobra.Command {
	return &cobra.Command{
		Use:   "subfinder",
		Short: Description,
		Args:  cobra.ArbitraryArgs,
		RunE: func(cmd *cobra.Command, args []string) error {
			bin, err := exec.LookPath("subfinder")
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