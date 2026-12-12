testing
testShouldPass
	self assert: (SmalltalkCI shouldPass: self).
	self deny: (SmalltalkCI shouldPass: (self class selector: #expectedFailureFixture))