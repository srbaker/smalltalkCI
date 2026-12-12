accessing
passed
	(SmalltalkCI shouldPass: testCase)
		ifTrue: [ ^ testError isNil ]
		ifFalse: [ ^ testError isNil not ]