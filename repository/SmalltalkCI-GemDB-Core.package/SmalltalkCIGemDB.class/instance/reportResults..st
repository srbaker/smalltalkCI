executing
reportResults: aTestRunner
	"As SmalltalkCIGemstone does, with the GemDB reporters"

	self reportFilePath
		ifNil: [ SCIGemDBTestReporterStdout report: aTestRunner spec: self spec ]
		ifNotNil: [ :filePath |
			SmalltalkCI
				forceNewFileNamed: filePath
				do: [ :stream | SCIGemStoneTestReporterFile report: aTestRunner spec: self spec on: stream ] ].
	produceXMLLog
		ifTrue: [
			SCIGemDBTestReporterXML
				report: aTestRunner
				spec: self spec
				xmlLogDirPath: xmlLogDirPath ]
