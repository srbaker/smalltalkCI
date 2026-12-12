testing
testClassesInRowanPackage
	| classes |
	classes := SmalltalkCIGemDB classesInPackage: 'SmalltalkCI-GemDB-Tests'.
	self assert: (classes includes: SmalltalkCIGemDBTest).
	self assert: (classes includes: SCIGemDBTestExclusions).
	self deny: (classes includes: SmalltalkCIGemDB).
	self assert: classes size equals: classes asSet size.
	self assert: (SmalltalkCIGemDB classesInPackage: 'SCIGemDB-NoSuchPackage') isEmpty
