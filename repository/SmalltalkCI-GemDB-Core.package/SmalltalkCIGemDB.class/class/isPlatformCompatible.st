compatibility
isPlatformCompatible
	"A GemDB stone has Rowan and no Metacello"

	^ (Smalltalk includesKey: #Rowan) and: [ (Smalltalk includesKey: #Metacello) not ]
