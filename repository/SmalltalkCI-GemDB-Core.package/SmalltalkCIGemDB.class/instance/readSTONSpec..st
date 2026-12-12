external-deprecated
readSTONSpec: aFilePath
	"As SmalltalkCIGemstone does, without ServerFileDirectory"

	SmalltalkCI deprecated: 'Use "SmalltalkCISpec>>fromFile:" instead'.
	projectDirectory := self class dirname: aFilePath.
	self spec: (SmalltalkCISpec fromFile: aFilePath)
