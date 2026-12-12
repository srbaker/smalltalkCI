accessing
errored
	testError
		ifNotNil: [ ^ (SmalltalkCI shouldPass: self testCase) and: [ (self testError isKindOf: TestFailure) not ] ].
	^ false