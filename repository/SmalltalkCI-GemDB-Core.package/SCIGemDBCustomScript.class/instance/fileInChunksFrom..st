executing
fileInChunksFrom: aStream
	"Evaluate each chunk in aStream that has more than white space in it"

	[ aStream atEnd ] whileFalse: [
		| chunk |
		chunk := self nextChunkFrom: aStream.
		(chunk allSatisfy: [ :each | each isSeparator ])
			ifFalse: [ chunk evaluate ] ]
