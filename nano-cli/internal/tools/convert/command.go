package convert

import (
	"fmt"

	"github.com/spf13/cobra"
)

func NewCommand() *cobra.Command {
	return &cobra.Command{
		Use:   "convert <file> [from <input-format>] to <output-format>",
		Short: Description,
		Long:  HelpText,
		Args:  cobra.ArbitraryArgs,
		RunE: func(cmd *cobra.Command, args []string) error {
			if len(args) == 0 || (len(args) == 1 && args[0] == "help") {
				return cmd.Help()
			}
			return fmt.Errorf("convert is not implemented yet (received: %v)", args)
		},
	}
}
