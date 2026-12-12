testing
testRunClasses
	| runner |
	runner := SmalltalkCI testRunnerClass runClasses: { SCIGemDBSmalltalkTest. SmalltalkCI }.
	self assert: runner isSuccessful.
	self assert: runner totalTests equals: SCIGemDBSmalltalkTest testSelectors size