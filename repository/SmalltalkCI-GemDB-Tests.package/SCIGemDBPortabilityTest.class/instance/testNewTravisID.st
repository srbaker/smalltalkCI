testing
testNewTravisID
	| id |
	id := SmalltalkCI newTravisID.
	self assert: id size equals: 4.
	self assert: (id allSatisfy: [ :each | '0123456789abcdef' includes: each ]).
	self deny: id = '0000'