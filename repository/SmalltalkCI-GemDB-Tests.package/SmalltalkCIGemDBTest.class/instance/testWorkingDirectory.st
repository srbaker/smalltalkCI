testing
testWorkingDirectory
	self assert: SmalltalkCI workingDirectory equals: FileSystem workingDirectory fullName.
	self assert: SmalltalkCI platformClass imagePath equals: SmalltalkCI workingDirectory
