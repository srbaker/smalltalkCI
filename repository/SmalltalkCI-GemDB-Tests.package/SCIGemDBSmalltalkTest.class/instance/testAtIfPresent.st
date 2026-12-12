testing
testAtIfPresent
	self assert: (facade at: #SmalltalkCI ifPresent: [ :class | class name ]) = #SmalltalkCI.
	self assert: (facade at: #SCIGemDBNoSuchGlobal ifPresent: [ :class | #present ]) isNil.
	self assert: (facade at: #Metacello ifPresent: [ :class | #present ]) isNil