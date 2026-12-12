executing
fileInFrom: aDirectory
	SmalltalkCI
		readOnlyFileNamed: aDirectory , SmalltalkCI pathNameDelimiter , self path
		do: [ :stream | self fileInChunksFrom: stream ]
