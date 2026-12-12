accessing
at: aKey ifAbsent: aBlock
	"Answer the value bound to aKey in the session's symbol list. A name bound to nil is a placeholder (see SmalltalkCIGemDBPreload) and counts as absent."

	| association |
	association := self symbolList resolveSymbol: aKey asSymbol.
	^ (association isNil or: [ association value isNil ])
		ifTrue: [ aBlock value ]
		ifFalse: [ association value ]