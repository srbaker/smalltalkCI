executing
rowanSpecificationIn: aProjectDirectory
	"Answer Rowan's load specification, read from specUrl and set up to load the project from aProjectDirectory. If Rowan cannot read the spec, signal an SCIError with Rowan's message."

	| url rowanSpec |
	url := self specUrlIn: aProjectDirectory.
	rowanSpec := [ (self rowanClassNamed: #RwSpecification) fromUrl: url ]
		on: Error
		do: [ :ex | ex return: (SCIError signal: 'Could not read the Rowan load spec ' , url , ': ' , ex description) ].
	rowanSpec projectsHome: (self projectsHomeIn: aProjectDirectory).
	(self projectAliasIn: aProjectDirectory)
		ifNotNil: [ :alias | rowanSpec projectAlias: alias ].
	self componentNames
		ifNotNil: [ :names | rowanSpec componentNames: names asArray ].
	^ rowanSpec