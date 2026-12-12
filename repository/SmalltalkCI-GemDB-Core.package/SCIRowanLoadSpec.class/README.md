I load a Rowan project on GemDB, from a Rowan load spec in the project's checkout:

	SCIRowanLoadSpec {
		#specUrl : 'rowan/specs/MyProject.ston',
		#projectsHome : '/path/to/projects',
		#componentNames : [ 'Core', 'Tests' ],
		#platforms : [ #gemdb ]
	}

#specUrl is a URL (file:, https:) or a path; a relative path resolves against the project directory. #projectsHome is optional: by default it is the project directory's parent, and Rowan loads the project from the project directory itself, whatever it is called. With an explicit #projectsHome, Rowan loads it from projectsHome/<project name>. #componentNames is optional and defaults to the load spec's own components. I am compatible only with #gemdb.

I answer the notifications a Rowan load raises (revision change, class initialization, class deletion) and print and resume Warnings, so an unattended build never waits on a person. If Rowan cannot read the spec I signal an SCIError with Rowan's message; any other load error, such as a compile error, is Rowan's own and fails the load with its message.
