Class {
	#name : 'SCIRowanFixtureClass',
	#superclass : 'Object',
	#classInstVars : [
		'initialized'
	],
	#category : 'SCIRowanFixture-Core'
}

{ #category : 'initialization' }
SCIRowanFixtureClass class >> initialize [
	initialized := true
]

{ #category : 'testing' }
SCIRowanFixtureClass class >> isInitialized [
	^ initialized == true
]

{ #category : 'accessing' }
SCIRowanFixtureClass >> answer [
	^ 42
]
