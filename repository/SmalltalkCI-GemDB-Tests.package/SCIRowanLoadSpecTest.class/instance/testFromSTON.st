testing
testFromSTON
	| loading |
	loading := (SmalltalkCISpec fromStream: 'SmalltalkCISpec {
	#loading : [
		SCIRowanLoadSpec {
			#specUrl : ''rowan/specs/Foo.ston'',
			#projectsHome : ''/projects/home'',
			#componentNames : [ ''Core'', ''Tests'' ],
			#platforms : [ #gemdb ]
		}
	]
}' readStream) loading.
	self assert: loading size = 1.
	spec := loading first.
	self assert: spec class == SCIRowanLoadSpec.
	self assert: spec specUrl = 'rowan/specs/Foo.ston'.
	self assert: spec projectsHome = '/projects/home'.
	self assert: spec componentNames asArray = #( 'Core' 'Tests' ).
	self assert: spec platforms asArray = #( #gemdb ).
	self assert: spec isComplete