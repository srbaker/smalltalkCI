compatibility
hash: aString maxLength: aLength
	"As SmalltalkCIGemstone does, without String>>truncateTo:, which GemDB lacks"

	| hex |
	hex := aString hash asHexString asLowercase.
	^ hex copyFrom: 1 to: (hex size min: aLength)
