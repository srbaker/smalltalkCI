testing
testAtIfAbsent
	self assert: (facade at: #SmalltalkCI ifAbsent: [ nil ]) == SmalltalkCI.
	self assert: (facade at: #SCIGemDBNoSuchGlobal ifAbsent: [ #absent ]) == #absent