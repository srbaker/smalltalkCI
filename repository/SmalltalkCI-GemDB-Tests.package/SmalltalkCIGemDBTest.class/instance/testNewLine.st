testing
testNewLine
	self assert: SmalltalkCIGemDB newLine equals: (String with: Character cr with: Character lf).
	self assert: SmalltalkCI newLine equals: (String with: Character cr)
