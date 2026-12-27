package cli

import (
	"github.com/spf13/cobra"

	"nano/internal/tools/convert"
	"nano/internal/tools/ffuf"
	"nano/internal/tools/httpx"
	"nano/internal/tools/subfinder"
)

// Tool describes one independently implemented Nano command.
type Tool struct {
	Name        string
	Description string
	Command     *cobra.Command
}

// Tools is the central, static registry. Add new tools here.
var Tools = []Tool{
	{
		Name:        ffuf.Name,
		Description: ffuf.Description,
		Command:     ffuf.NewCommand(),
	},
	{
		Name:        convert.Name,
		Description: convert.Description,
		Command:     convert.NewCommand(),
	},
	{
		Name:        subfinder.Name,
		Description: subfinder.Description,
		Command:     subfinder.NewCommand(),
	},
	{
		Name:        httpx.Name,
		Description: httpx.Description,
		Command:     httpx.NewCommand(),
	},
}