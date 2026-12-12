running
projectSuite
	"The tests of the classes the SmalltalkCI Rowan project defines, less excludedTests"

	| suite excluded classes |
	suite := TestSuite named: 'SmalltalkCI on GemDB'.
	excluded := self excludedTests.
	classes := ((Rowan projectNamed: 'SmalltalkCI') definedClasses
		select: [ :each | (each inheritsFrom: TestCase) and: [ each isAbstract not ] ])
			asSortedCollection: [ :a :b | a name <= b name ].
	classes do: [ :each |
		each buildSuiteFromSelectors tests do: [ :test |
			(excluded includesKey: (self nameOf: test))
				ifFalse: [ suite addTest: test ] ] ].
	^ suite