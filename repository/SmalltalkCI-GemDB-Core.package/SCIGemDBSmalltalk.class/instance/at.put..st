accessing
at: aKey put: anObject
	"Bind aKey in UserGlobals, the user's own dictionary, as GLASS's Smalltalk does"

	^ (self symbolList objectNamed: #UserGlobals) at: aKey asSymbol put: anObject