accessing
failed
	testError
		ifNil: [ ^ (SmalltalkCI shouldPass: self testCase) not ]
		ifNotNil: [ ^ (SmalltalkCI shouldPass: testCase) and: [ testError isKindOf: TestFailure ] ]