running
runProjectTestsReport
	"Run projectSuite. Answer a report with a line per excluded test (EXCLUDED, with the reason), per failure (FAIL) and per error (ERROR), then a TOTAL line"

	| result stream excluded |
	result := self projectSuite run.
	stream := WriteStream on: String new.
	excluded := self excludedTests.
	excluded keys asSortedCollection do: [ :each |
		stream nextPutAll: 'EXCLUDED ' , each , ' -- ' , (excluded at: each); lf ].
	(result failures collect: [ :each | self nameOf: each ]) asSet asSortedCollection do: [ :each |
		stream nextPutAll: 'FAIL ' , each; lf ].
	(result errors collect: [ :each | self nameOf: each ]) asSet asSortedCollection do: [ :each |
		stream nextPutAll: 'ERROR ' , each; lf ].
	stream
		nextPutAll: 'TOTAL run=' , result runCount printString;
		nextPutAll: ' passed=' , result passedCount printString;
		nextPutAll: ' failures=' , result failureCount printString;
		nextPutAll: ' errors=' , result errorCount printString;
		nextPutAll: ' excluded=' , excluded size printString.
	^ stream contents