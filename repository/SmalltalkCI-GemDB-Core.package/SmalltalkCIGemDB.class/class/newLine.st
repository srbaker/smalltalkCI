compatibility
newLine
	"CR LF, as SmalltalkCIGemstone answers; GemDB's String has no crlf"

	^ String with: Character cr with: Character lf
