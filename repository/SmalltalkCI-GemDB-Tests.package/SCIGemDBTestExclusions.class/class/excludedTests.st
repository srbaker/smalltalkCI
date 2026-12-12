accessing
excludedTests
	"The tests of the SmalltalkCI project that do not apply on GemDB, as a Dictionary from 'Class>>selector' to the reason"

	| fixture |
	fixture := 'needs the SCIExcludedTests fixture; SmalltalkCI-Excluded-Tests is not loaded on GemDB because it extends Object, which DataCurator may not change'.
	^ Dictionary new
		at: 'SCIGemStoneMonticelloLoadSpecTest>>testAddLoadedClassesFrom' put: 'Monticello only: needs MCOrganizationDefinition';
		at: 'SCIMonticelloLoadSpecTest>>testRepository' put: 'Monticello only: needs MCHttpRepository';
		at: 'SmalltalkCISpecTest>>testClassesToTest' put: 'Metacello only: expects a SCIMetacelloLoadSpec to answer the classes of the BaselineOfSmalltalkCI registration';
		at: 'SCITestRunnerTest>>testRunClasses' put: fixture;
		at: 'SCITestRunnerTest>>testRunSpecNamed' put: fixture;
		at: 'SCITestReporterXMLTest>>testReportFailure' put: fixture;
		at: 'SCITestReporterXMLTest>>testReportSuccess' put: 'runs every SmalltalkCITest and expects all of them to pass, but SmalltalkCITest>>testClassesFrom ' , fixture;
		at: 'SmalltalkCITest>>testClassesFrom' put: fixture;
		yourself