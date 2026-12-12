accessing
loadedClasses
	"The classes the loaded Rowan project defines, which SmalltalkCISpec>>classesToTest tests by default"

	^ loadedProjectName
		ifNil: [ #() ]
		ifNotNil: [ :name | (Rowan projectNamed: name) definedClasses asArray ]