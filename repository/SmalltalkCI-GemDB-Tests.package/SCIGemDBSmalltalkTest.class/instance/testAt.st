testing
testAt
	self assert: (facade at: #SmalltalkCI) == SmalltalkCI.
	self assert: (facade at: 'SmalltalkCI') == SmalltalkCI.
	self should: [ facade at: #SCIGemDBNoSuchGlobal ] raise: Error