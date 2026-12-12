testing
testDefaults
	self assert: spec specUrl isNil.
	self assert: spec projectsHome isNil.
	self assert: spec componentNames isNil.
	self assert: spec platforms isEmpty.
	self deny: spec isComplete.
	self assert: spec loadedClasses isEmpty