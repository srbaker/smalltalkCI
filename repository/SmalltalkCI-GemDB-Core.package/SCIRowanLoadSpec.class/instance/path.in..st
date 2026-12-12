private
path: aPath in: aDirectory
	(aPath beginsWith: '/') ifTrue: [ ^ aPath ].
	^ (self withoutTrailingDelimiter: aDirectory) , '/' , aPath