package ffuf

const (
	Name        = "ffuf"
	Description = "Run ffuf with its regular command-line options"
	HelpText    = `Run the ffuf executable found on PATH.

All arguments after "nano ffuf" are forwarded to ffuf unchanged.

Examples:
  nano ffuf -u https://example.com/FUZZ -w words.txt
  nano ffuf -mc 200,301 -u https://example.com/FUZZ -w words.txt
  nano ffuf -h`
)
