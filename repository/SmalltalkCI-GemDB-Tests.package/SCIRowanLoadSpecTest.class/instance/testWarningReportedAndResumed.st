testing
testWarningReportedAndResumed
	"A Warning during the load is printed and resumed, so an unattended build neither halts nor hides it"

	| escaped |
	escaped := false.
	spec specUrl: 'rowan/specs/SCIRowanFixture.ston'.
	[ self load: spec from: 'fixture-rowan-warning' ]
		on: Warning
		do: [ :ex | escaped := true. ex resume: true ].
	self deny: escaped.
	self assert: (self classNamed: #SCIRowanFixtureClass) notNil.
	self assert: (SCIRowanLoadSpecMockPlatform stdout contents includesString: 'sciRowanFixtureWarning')