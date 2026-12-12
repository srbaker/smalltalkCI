testing
testClassesToTestExcludesClasses
	| spec classes |
	spec := SmalltalkCISpec new.
	spec testing: (Dictionary new
		add: #'allTestCases' -> true;
		add: #'exclude' -> (Dictionary new
			add: #'classes' -> #(#SCIGemDBPortabilityTest #SCIGemDBNoSuchClass);
			yourself);
		yourself).
	classes := spec classesToTest.
	self assert: (classes includes: SCIGemDBSmalltalkTest).
	self deny: (classes includes: SCIGemDBPortabilityTest)