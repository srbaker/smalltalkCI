private
nextChunkFrom: aStream
	"Answer the text up to the next single ! (or the end), with each !! read as !"

	| chunk |
	chunk := WriteStream on: String new.
	[ aStream atEnd ] whileFalse: [
		| each |
		each := aStream next.
		each = $!
			ifTrue: [
				(aStream atEnd not and: [ aStream peek = $! ])
					ifFalse: [ ^ chunk contents ].
				aStream next ].
		chunk nextPut: each ].
	^ chunk contents
