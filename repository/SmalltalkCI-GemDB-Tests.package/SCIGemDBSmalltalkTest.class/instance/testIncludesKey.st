testing
testIncludesKey
	self assert: (facade includesKey: #SmalltalkCI).
	self deny: (facade includesKey: #SCIGemDBNoSuchGlobal).
	self deny: (facade includesKey: #Metacello)