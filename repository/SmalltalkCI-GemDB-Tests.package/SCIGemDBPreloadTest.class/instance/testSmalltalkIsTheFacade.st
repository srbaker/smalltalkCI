testing
testSmalltalkIsTheFacade
	self assert: Smalltalk class == SCIGemDBSmalltalk.
	self assert: (Smalltalk at: #SmalltalkCI) == SmalltalkCI