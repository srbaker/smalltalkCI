helpers
getAuthor
	"GemDB has no author (GLASS kept one in MCPlatformSupport). Keep one for the session, smalltalkCI's default unless set, so that ensureAuthor never needs Metacello to set it."

	| author |
	author := SessionTemps current at: #SmalltalkCIGemDBAuthor ifAbsent: [ '' ].
	^ author isEmpty
		ifTrue: [ self defaultAuthor ]
		ifFalse: [ author ]
