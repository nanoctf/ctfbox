package convert

const (
	Name        = "convert"
	Description = "Convert files between formats"
	HelpText    = `Convert files between formats.

Syntax:
  nano convert <file> to <output-format>
  nano convert <file> from <input-format> to <output-format>

The optional "from" format overrides automatic input-format detection.

Examples:
  nano convert image.webp to png
  nano convert file.bin from pdf to jpg`
)
