testing
testPlatformSymbol
	self assert: SmalltalkCIGemDB platformSymbol equals: #gemdb.
	self assert: SmalltalkCI platformClass == SmalltalkCIGemDB.
	self assert: SmalltalkCI platformSymbol equals: #gemdb
