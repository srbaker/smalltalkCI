organization
categories
	"Answer the names of the categories of the classes in the session's symbol list"

	| categories |
	categories := Set new.
	self classesDo: [ :class | categories add: class category asString ].
	^ categories asArray