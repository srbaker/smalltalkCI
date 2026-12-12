testing
testOnlyCompatibleWithGemDB
	self assert: (spec isPlatformCompatible: #gemdb).
	#( #gemstone #pharo #squeak #gtoolkit ) do: [ :each |
		self deny: (spec isPlatformCompatible: each) ].
	spec platforms: #( #gemdb ).
	self assert: (spec isPlatformCompatible: #gemdb).
	spec platforms: #( #gemstone #pharo ).
	self deny: (spec isPlatformCompatible: #gemdb).
	self deny: (spec isPlatformCompatible: #gemstone).
	spec platforms: nil.
	SCIRowanLoadSpecMockPlatform installAs: #gemdb during: [ self assert: spec isPlatformCompatible ].
	SCIRowanLoadSpecMockPlatform installAs: #gemstone during: [ self deny: spec isPlatformCompatible ]