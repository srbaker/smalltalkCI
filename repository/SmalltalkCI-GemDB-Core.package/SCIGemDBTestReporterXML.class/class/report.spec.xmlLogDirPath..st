executing
report: aSCITestRunner spec: aSCISpec xmlLogDirPath: xmlLogDirPath
	| report |
	report := WriteStream on: String new.
	self report: aSCITestRunner spec: aSCISpec on: report.
	SmalltalkCI
		forceNewFileNamed: (self xmlFileNamed: aSCITestRunner suiteName in: xmlLogDirPath)
		do: [ :stream | stream nextPutAll: report contents encodeAsUTF8 ]
