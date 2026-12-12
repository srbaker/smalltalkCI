testing
testOrganizationListAtCategoryNamed
	| names |
	names := facade organization listAtCategoryNamed: 'SmalltalkCI-GemDB-Tests'.
	self assert: (names includes: #SCIGemDBSmalltalkTest).
	self deny: (names includes: #SmalltalkCI).
	self assert: (names detect: [ :each | each isSymbol not ] ifNone: [ nil ]) isNil