testing
testLoadAndTestSignalsOnRed
	| error |
	SessionTemps current at: #SCIGemDBFixtureShouldFail put: true.
	error := [ SmalltalkCIGemDB loadAndTest: self fixtureSpecPath xmlLogDirPath: self fixtureDirectory. nil ]
		on: SCIError
		do: [ :ex | ex return: ex ].
	self assert: error notNil.
	self assert: error messageText equals: '[test failure]'.
	self assert: (self fixtureXML includesString: 'failures="1"').
	self deny: (SmalltalkCI fileExists: SmalltalkCI buildStatusFile)
