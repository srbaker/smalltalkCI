testing
testLoadAndTestReturnsOnGreen
	SmalltalkCIGemDB loadAndTest: self fixtureSpecPath xmlLogDirPath: self fixtureDirectory.
	self deny: (SmalltalkCI fileExists: SmalltalkCI buildStatusFile)
