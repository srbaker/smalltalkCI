testing
testClassesOfRowanProjects
	| classes |
	classes := SmalltalkCIGemDB classesOfProjects: #( 'SmalltalkCI' 'SCIGemDBNoSuchProject' ).
	self assert: (classes includes: SmalltalkCI).
	self assert: (classes includes: SmalltalkCIGemDB).
	self assert: (classes includes: SmalltalkCIGemDBTest).
	self deny: (classes includes: Object).
	self assert: (SmalltalkCIGemDB classesOfProjects: #( 'SCIGemDBNoSuchProject' )) isEmpty
