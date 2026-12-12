running
tearDown
	self fixtureProjectNames do: [ :each | self unloadProjectNamed: each ]