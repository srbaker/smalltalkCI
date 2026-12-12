build-status
reportToBuildStatusFile: aMessage
	self forceNewFileNamed: self buildStatusFile do: [ :stream |
		"Manually convert cr to crlf"
		stream nextPutAll: (aMessage copyReplaceAll: (String with: Character cr) with: (String with: Character cr with: Character lf)) ]