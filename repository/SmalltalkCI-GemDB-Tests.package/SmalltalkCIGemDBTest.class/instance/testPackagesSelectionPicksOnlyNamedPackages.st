testing
testPackagesSelectionPicksOnlyNamedPackages
	| spec classes |
	spec := SmalltalkCISpec new.
	spec testing: (Dictionary new
		add: #'packages' -> #( 'SmalltalkCI-GemDB-*' );
		yourself).
	classes := spec classesToTest.
	self assert: (classes includes: SmalltalkCIGemDBTest).
	self assert: (classes includes: SmalltalkCIGemDB).
	self deny: (classes includes: SmalltalkCITest).
	self deny: (classes includes: SmalltalkCI).
	self assert: classes asSet
		equals: ((SmalltalkCIGemDB classesInPackage: 'SmalltalkCI-GemDB-Core') ,
			(SmalltalkCIGemDB classesInPackage: 'SmalltalkCI-GemDB-Tests')) asSet
