testing
testCompileErrorFailsLoad
	| error |
	spec specUrl: 'rowan/specs/SCIRowanBrokenFixture.ston'.
	[ self load: spec from: 'fixture-rowan-broken-method' ]
		on: Error
		do: [ :ex | error := ex ].
	self assert: error notNil.
	self assert: (error messageText includesString: 'sciRowanFixtureUndefinedVariable')