compatibility
forceNewFileNamed: aFilename do: aBlock
	| file |
	file := GsFile openWriteOnServer: aFilename.
	file ifNil: [ self error: 'Cannot write ' , aFilename , ': ' , GsFile serverErrorString asString ].
	^ [ aBlock value: file ] ensure: [ file close ]
