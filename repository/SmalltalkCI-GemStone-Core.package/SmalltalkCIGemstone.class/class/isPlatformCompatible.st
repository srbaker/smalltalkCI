compatibility
isPlatformCompatible
	Smalltalk at: #'SystemVersion'
		ifPresent: [ :cl | ^ false ].
	"A Rowan stone without Metacello is GemDB's (SmalltalkCIGemDB)"
	((Smalltalk includesKey: #Rowan) and: [ (Smalltalk includesKey: #Metacello) not ])
		ifTrue: [ ^ false ].
	^ true
