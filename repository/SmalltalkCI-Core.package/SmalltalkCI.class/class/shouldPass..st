compatibility
shouldPass: aTestCase
	"TestCase>>shouldPass, which not every SUnit has: a test should pass unless its selector is one of its expectedFailures"
	^ (aTestCase respondsTo: #shouldPass)
		ifTrue: [ aTestCase shouldPass ]
		ifFalse: [ ((aTestCase respondsTo: #expectedFailures)
			and: [ aTestCase expectedFailures includes: aTestCase selector ]) not ]