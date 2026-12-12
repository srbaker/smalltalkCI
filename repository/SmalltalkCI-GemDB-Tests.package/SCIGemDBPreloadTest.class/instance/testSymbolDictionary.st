testing
testSymbolDictionary
	self
		assert: (System myUserProfile symbolList dictionaryAndSymbolOf: SmalltalkCI) first name
		equals: #SmalltalkCIGlobals