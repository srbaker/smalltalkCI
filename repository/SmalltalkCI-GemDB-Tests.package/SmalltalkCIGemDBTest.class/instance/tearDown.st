running
tearDown
	SessionTemps current removeKey: #SCIGemDBFixtureShouldFail ifAbsent: [ nil ].
	{ self fixtureSpecPath. self fixtureXMLPath } do: [ :each |
		(SmalltalkCI fileExists: each) ifTrue: [ SmalltalkCI deleteFile: each ] ].
	GsFile removeServerDirectory: self fixtureDirectory
