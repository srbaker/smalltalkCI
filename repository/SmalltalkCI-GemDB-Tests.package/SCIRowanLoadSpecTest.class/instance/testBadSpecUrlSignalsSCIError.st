testing
testBadSpecUrlSignalsSCIError
	| error |
	spec specUrl: 'rowan/specs/NoSuchSpec.ston'.
	[ self load: spec from: 'fixture-rowan' ]
		on: SCIError
		do: [ :ex | error := ex ].
	self assert: error notNil.
	self assert: (error messageText includesString: (self fixtureDirectory: 'fixture-rowan') , '/rowan/specs/NoSuchSpec.ston')