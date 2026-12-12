private
contract: aString to: smallSize
	"Answer aString, or a copy shortened to smallSize with an ellipsis in the middle, as String>>contractTo: does on Pharo and Squeak"

	| leftSize |
	aString size <= smallSize ifTrue: [ ^ aString ].
	smallSize < 5 ifTrue: [ ^ aString copyFrom: 1 to: smallSize ].
	leftSize := smallSize - 2 // 2.
	^ aString
		copyReplaceFrom: leftSize + 1
		to: aString size - (smallSize - leftSize - 3)
		with: '...'
