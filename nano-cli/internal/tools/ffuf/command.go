package ffuf

import (
	"fmt"
	"os"
	"os/exec"

	"github.com/spf13/cobra"
)

func NewCommand() *cobra.Command {
	return &cobra.Command{
		Use:                "ffuf [ffuf options]",
		Short:              Description,
		Long:               HelpText,
		DisableFlagParsing: true,
		Args:               cobra.ArbitraryArgs,
		RunE: func(cmd *cobra.Command, args []string) error {
			if len(args) == 1 && (args[0] == "help" || args[0] == "--help" || args[0] == "-h") {
				return cmd.Help()
			}

			path, err := exec.LookPath("ffuf")
			if err != nil {
				return fmt.Errorf("ffuf was not found on PATH; install ffuf or add its directory to PATH")
			}

			child := exec.Command(path, args...)
			child.Stdin = os.Stdin
			child.Stdout = os.Stdout
			child.Stderr = os.Stderr
			child.Env = os.Environ()

			if err := child.Run(); err != nil {
				if exitErr, ok := err.(*exec.ExitError); ok {
					return &ExitCodeError{Code: exitErr.ExitCode()}
				}
				return fmt.Errorf("run ffuf: %w", err)
			}
			return nil
		},
	}
}

// ExitCodeError preserves the exit status returned by ffuf.
type ExitCodeError struct {
	Code int
}

func (e *ExitCodeError) Error() string {
	return fmt.Sprintf("ffuf exited with status %d", e.Code)
}
