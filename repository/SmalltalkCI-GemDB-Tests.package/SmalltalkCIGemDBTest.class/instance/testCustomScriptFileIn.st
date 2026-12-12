testing
testCustomScriptFileIn
	| path |
	path := SmalltalkCI workingDirectory , '/__sciGemDBCustomScript.st'.
	SmalltalkCI
		forceNewFileNamed: path
		do: [ :stream | stream nextPutAll: 'UserGlobals at: #SCIGemDBCustomScriptResult put: 3 + 4!
UserGlobals at: #SCIGemDBCustomScriptResult put: (UserGlobals at: #SCIGemDBCustomScriptResult) printString , ''!!''.
' ].
	[ (SCICustomScript newForPath: '__sciGemDBCustomScript.st') fileInFrom: SmalltalkCI workingDirectory.
	self assert: (UserGlobals at: #SCIGemDBCustomScriptResult) equals: '7!' ]
		ensure: [
			SmalltalkCI deleteFile: path.
			UserGlobals removeKey: #SCIGemDBCustomScriptResult ifAbsent: [ nil ] ]
