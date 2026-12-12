testing
testTimeToRun
	| milliseconds |
	milliseconds := SmalltalkCI timeToRun: [ (Delay forMilliseconds: 20) wait ].
	self assert: milliseconds >= 20