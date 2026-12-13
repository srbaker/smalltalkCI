Class {
	#name : 'FixtureFailingTest',
	#superclass : 'TestCase',
	#category : 'Fixture-Failing'
}

{ #category : 'tests' }
FixtureFailingTest >> testError [
	nil sciFixtureNoSuchMessage
]

{ #category : 'tests' }
FixtureFailingTest >> testFailure [
	self assert: 3 + 4 equals: 8
]
