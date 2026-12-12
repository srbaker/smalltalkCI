testing
testDeletedClassNotificationResumed
	"Reloading the fixture without its extra class deletes that class. The spec answers Rowan's notification itself, so a handler outside the load never sees it."

	| escaped |
	self
		load: (SCIRowanLoadSpec new specUrl: 'rowan/specs/SCIRowanFixture.ston'; yourself)
		from: 'fixture-rowan-extra-class'.
	self assert: (self classNamed: #SCIRowanFixtureExtraClass) notNil.
	escaped := false.
	spec specUrl: 'rowan/specs/SCIRowanFixture.ston'.
	[ self load: spec from: 'fixture-rowan' ]
		on: (self rowanClassNamed: #RwDeleteClassFromSystemNotification)
		do: [ :ex | escaped := true. ex resume: false ].
	self deny: escaped.
	self assert: (self classNamed: #SCIRowanFixtureExtraClass) isNil