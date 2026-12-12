private
unloadProjectNamed: aProjectName
	"Unload a fixture project and drop the symbol dictionary its load added"

	| dictionaryName |
	(Rowan projectNames includes: aProjectName)
		ifTrue: [ (Rowan projectNamed: aProjectName) unload ].
	dictionaryName := (aProjectName , 'Globals') asSymbol.
	{ System myUserProfile symbolList. GsCurrentSession currentSession symbolList }
		do: [ :symbolList |
			(symbolList detect: [ :each | each name = dictionaryName ] ifNone: [ nil ])
				ifNotNil: [ :dictionary | symbolList remove: dictionary ] ]