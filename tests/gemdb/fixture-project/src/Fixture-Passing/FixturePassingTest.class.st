Class {
	#name : 'FixturePassingTest',
	#superclass : 'TestCase',
	#category : 'Fixture-Passing'
}

{ #category : 'tests' }
FixturePassingTest >> testAddition [
	self assert: 3 + 4 equals: 7
]

{ #category : 'tests' }
FixturePassingTest >> testString [
	self assert: ('smalltalk' copyFrom: 1 to: 5) equals: 'small'
]
