testing
testInstallMetacelloIsNoop
	SmalltalkCIGemDB installMetacello.
	self deny: SmalltalkCI isMetacelloInstalled
