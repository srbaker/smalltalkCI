testing
testMetacelloAndMonticelloSpecsRefuseToLoad
	| smalltalkCI metacelloSpec monticelloSpec |
	smalltalkCI := SmalltalkCI basicNew initialize.
	smalltalkCI projectDirectory: '/no/such/project'.
	metacelloSpec := SCIMetacelloLoadSpec new baseline: 'Foo'; yourself.
	monticelloSpec := SCIMonticelloLoadSpec new
		url: 'http://example.com/';
		packages: #('Foo');
		yourself.
	self should: [ metacelloSpec loadProjectOn: smalltalkCI ] raise: SCIError.
	self should: [ monticelloSpec loadProjectOn: smalltalkCI ] raise: SCIError
