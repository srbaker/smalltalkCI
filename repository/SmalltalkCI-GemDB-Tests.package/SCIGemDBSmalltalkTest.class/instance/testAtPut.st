testing
testAtPut
	facade at: self temporaryGlobalName put: 42.
	self assert: (facade at: self temporaryGlobalName) = 42.
	self assert: (UserGlobals at: self temporaryGlobalName) = 42