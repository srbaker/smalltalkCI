public-api
loadAndTest: aFilenameString xmlLogDirPath: aDirectory
	"Load and test the project that the smalltalkCI spec in aFilenameString describes, from the spec's directory, and write the JUnit XML report to aDirectory as <spec name>.xml. Answer normally if the build is green. Otherwise signal an SCIError whose messageText is the build status ('[test failure]', or the load error), so that a topaz script with iferr exits non-zero. Leaves no build status file behind: the caller decides what to report."

	| smalltalkCI |
	smalltalkCI := self basicNew initialize.
	smalltalkCI
		spec: (SmalltalkCISpec fromFile: aFilenameString);
		projectDirectory: (self dirname: aFilenameString);
		xmlLogDirPath: aDirectory.
	smalltalkCI load.
	self consumeBuildStatus.
	smalltalkCI test.
	self consumeBuildStatus
