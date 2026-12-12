testing
testLoadsOnlyTheNamedComponents
	spec
		specUrl: 'rowan/specs/SCIRowanFixture.ston';
		componentNames: #( 'Core' ).
	self load: spec from: 'fixture-rowan-extra-class'.
	self assert: (self classNamed: #SCIRowanFixtureClass) notNil.
	self assert: (self classNamed: #SCIRowanFixtureExtraClass) isNil