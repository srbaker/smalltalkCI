resolving
projectAliasIn: aProjectDirectory
	"Answer the name of the directory in projectsHome that holds the project: the name of aProjectDirectory if projectsHome is its parent by default, so a checkout under any name loads, or nil for Rowan's default, the project name"

	^ self projectsHome
		ifNil: [ (self withoutTrailingDelimiter: aProjectDirectory) copyAfterLast: $/ ]
		ifNotNil: [ nil ]