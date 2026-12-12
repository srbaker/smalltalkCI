class organization
classesInPackage: packageName
	"The classes the loaded Rowan package defines; none if there is no such package"

	| loadedPackage |
	loadedPackage := Rowan image loadedPackageNamed: packageName ifAbsent: [ ^ #() ].
	^ (loadedPackage loadedClasses values collect: [ :each | each handle ]) asArray
