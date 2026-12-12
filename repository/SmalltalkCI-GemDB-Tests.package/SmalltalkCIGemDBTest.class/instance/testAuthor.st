testing
testAuthor
	| previous |
	previous := SmalltalkCIGemDB getAuthor.
	[ SmalltalkCIGemDB setAuthor: 'sciGemDBTestAuthor'.
	self assert: SmalltalkCIGemDB getAuthor equals: 'sciGemDBTestAuthor'.
	SmalltalkCIGemDB setAuthor: ''.
	self assert: SmalltalkCIGemDB getAuthor equals: SmalltalkCI defaultAuthor.
	"Every SmalltalkCI instance ensures there is an author"
	SmalltalkCI basicNew initialize.
	self assert: SmalltalkCIGemDB getAuthor equals: SmalltalkCI defaultAuthor ]
		ensure: [ SmalltalkCIGemDB setAuthor: previous ]
