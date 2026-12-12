executing
basicLoadProjectOn: aSmalltalkCI
	| rowanSpec resolved |
	rowanSpec := self rowanSpecificationIn: aSmalltalkCI projectDirectory.
	resolved := self withNotificationsAnsweredDo: [ rowanSpec resolveProject ].
	self withNotificationsAnsweredDo: [ resolved load ].
	loadedProjectName := rowanSpec projectName