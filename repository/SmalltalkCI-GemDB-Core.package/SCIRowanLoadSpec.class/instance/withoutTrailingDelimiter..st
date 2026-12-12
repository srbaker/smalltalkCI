private
withoutTrailingDelimiter: aPath
	^ (aPath size > 1 and: [ aPath last = $/ ])
		ifTrue: [ aPath allButLast ]
		ifFalse: [ aPath ]