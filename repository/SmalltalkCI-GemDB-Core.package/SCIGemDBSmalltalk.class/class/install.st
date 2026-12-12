installing
install
	"Bind Smalltalk in SmalltalkCIGlobals, where SmalltalkCIGemDBPreload bound it to nil, to a new instance of me. Updating the existing binding keeps the methods already compiled against it pointing at the facade."

	(System myUserProfile symbolList objectNamed: #SmalltalkCIGlobals)
		at: #Smalltalk
		put: self new