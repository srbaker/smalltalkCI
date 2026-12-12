testing
testLoadsFixtureProject
	| fixtureClass |
	spec specUrl: 'rowan/specs/SCIRowanFixture.ston'.
	self load: spec from: 'fixture-rowan'.
	fixtureClass := self classNamed: #SCIRowanFixtureClass.
	self assert: fixtureClass notNil.
	self assert: fixtureClass new answer = 42.
	self assert: (Rowan projectNamed: 'SCIRowanFixture') repositoryRootPath = (self fixtureDirectory: 'fixture-rowan').
	self assert: spec loadedClasses asArray = { fixtureClass }