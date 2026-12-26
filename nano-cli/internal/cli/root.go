package cli

import "github.com/spf13/cobra"

func New() *cobra.Command {
	root := &cobra.Command{
		Use:           "nano",
		Short:         "A modular command-line toolbox",
		Long:          "Nano is a modular CLI toolbox. Each tool is maintained in its own package.",
		SilenceUsage:  true,
		SilenceErrors: true,
	}

	for _, tool := range Tools {
		root.AddCommand(tool.Command)
	}

	return root
}
