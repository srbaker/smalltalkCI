compatibility
readOnlyFileNamed: aFilename do: aBlock
	"Evaluate aBlock with a ReadStream on the contents of the file (STON needs a positionable stream)"

	| file contents |
	file := GsFile openReadOnServer: aFilename.
	file ifNil: [ self error: 'Cannot read ' , aFilename , ': ' , GsFile serverErrorString asString ].
	contents := [ file contents ] ensure: [ file close ].
	^ aBlock value: (ReadStream on: contents)
