organization
listAtCategoryNamed: aCategory
	"Answer the names (Symbols) of the classes in the session's symbol list whose category is aCategory"

	| names |
	names := Set new.
	self classesDo: [ :class |
		class category asString = aCategory asString
			ifTrue: [ names add: class name asSymbol ] ].
	^ names asArray