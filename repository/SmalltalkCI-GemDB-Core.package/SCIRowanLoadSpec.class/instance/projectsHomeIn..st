resolving
projectsHomeIn: aProjectDirectory
	"Answer the directory Rowan looks for the project in: projectsHome (relative to aProjectDirectory), or the parent of aProjectDirectory by default"

	^ self projectsHome
		ifNil: [ (self withoutTrailingDelimiter: aProjectDirectory) copyUpToLast: $/ ]
		ifNotNil: [ :directory | self path: directory in: aProjectDirectory ]