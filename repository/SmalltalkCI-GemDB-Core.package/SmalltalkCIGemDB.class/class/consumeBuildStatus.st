build-status
consumeBuildStatus
	"Read and delete the build status file the last stage wrote; signal an SCIError with the status unless it is a success"

	| status |
	status := self readOnlyFileNamed: self buildStatusFile do: [ :stream | stream upToEnd ].
	self deleteFile: self buildStatusFile.
	status = '[success]'
		ifFalse: [ SCIError signal: status ]
