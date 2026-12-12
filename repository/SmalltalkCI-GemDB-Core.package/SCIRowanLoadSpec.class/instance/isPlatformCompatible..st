compatibility
isPlatformCompatible: aPlatformSymbol
	"Rowan loads only on GemDB, so #platforms can narrow but never widen that"

	^ aPlatformSymbol = #gemdb and: [ super isPlatformCompatible: aPlatformSymbol ]