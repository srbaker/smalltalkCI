testing
testReadSTONSpec
	| smalltalkCI warnings |
	warnings := SmalltalkCI deprecationWarnings copy.
	[ smalltalkCI := SmalltalkCIGemDB basicNew initialize.
	smalltalkCI readSTONSpec: self fixtureSpecPath.
	self assert: smalltalkCI spec name equals: 'sciGemDBFixture'.
	self assert: smalltalkCI projectDirectory equals: self fixtureDirectory ]
		ensure: [
			"readSTONSpec: is deprecated, and says so"
			SmalltalkCI deprecatedReset.
			SmalltalkCI deprecationWarnings addAll: warnings ]
