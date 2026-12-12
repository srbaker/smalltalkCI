testing
testClassInitializeNotificationResumed
	"Rowan asks whether to run the fixture class's class-side initialize. The spec answers yes itself, so a handler outside the load never sees the question."

	| escaped |
	escaped := false.
	spec specUrl: 'rowan/specs/SCIRowanFixture.ston'.
	[ self load: spec from: 'fixture-rowan' ]
		on: (self rowanClassNamed: #RwExecuteClassInitializeMethodsAfterLoadNotification)
		do: [ :ex | escaped := true. ex resume: false ].
	self deny: escaped.
	self assert: (self classNamed: #SCIRowanFixtureClass) isInitialized