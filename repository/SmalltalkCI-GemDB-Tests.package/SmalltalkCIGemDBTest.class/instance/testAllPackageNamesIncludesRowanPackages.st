testing
testAllPackageNamesIncludesRowanPackages
	| names |
	names := SmalltalkCIGemDB allPackageNames.
	(Rowan projectNamed: 'SmalltalkCI') packageNames
		do: [ :each | self assert: (names includes: each) ].
	self assert: (names includes: 'SmalltalkCI-GemDB-Core').
	self deny: (names includes: 'SCIGemDB-NoSuchPackage')
