testing
testXMLReportWrittenToDir
	| xml |
	SmalltalkCIGemDB loadAndTest: self fixtureSpecPath xmlLogDirPath: self fixtureDirectory.
	xml := self fixtureXML.
	self assert: (xml includesString: '<testsuite name="sciGemDBFixture" tests="1" failures="0" errors="0"').
	self assert: (xml includesString: 'name="testPassesUnlessToldToFail"')
