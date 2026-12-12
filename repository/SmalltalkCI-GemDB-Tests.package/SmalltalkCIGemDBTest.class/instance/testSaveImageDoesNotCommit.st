testing
testSaveImageDoesNotCommit
	UserGlobals at: #SCIGemDBUncommitted put: true.
	[ self deny: SmalltalkCIGemDB saveImage.
	self assert: System needsCommit ]
		ensure: [ UserGlobals removeKey: #SCIGemDBUncommitted ifAbsent: [ nil ] ]
