testing
testCustomScripts
	| spec |
	spec := SmalltalkCISpec new.
	spec preLoading: 'pre.st'.
	self assert: (spec customScripts: #preLoading) size equals: 1.
	self assert: (spec customScripts: 'postLoading') isEmpty