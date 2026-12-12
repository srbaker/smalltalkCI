accessing
passedUnexpectedly
	^ testError isNil and: [ (SmalltalkCI shouldPass: testCase) not ]