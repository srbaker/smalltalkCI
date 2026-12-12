class organization
classesOfProjects: projectList
	"The classes the loaded Rowan projects define"

	| classes |
	classes := Set new.
	projectList do: [ :projectName |
		Rowan
			projectNamed: projectName
			ifPresent: [ :project | classes addAll: project definedClasses ]
			ifAbsent: [ self printToStdout: 'Project ' , projectName printString , ' not registered (loaded)' ] ].
	^ classes
