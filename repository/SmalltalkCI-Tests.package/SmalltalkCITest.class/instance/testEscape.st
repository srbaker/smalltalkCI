testing
testEscape
	self assert: SmalltalkCI escape equals: (String with: (Character codePoint: 27))