testing
testFileRoundTrip
	| path contents |
	path := SmalltalkCI workingDirectory , '/__sciGemDBFileRoundTrip.txt'.
	[ SmalltalkCI forceNewFileNamed: path do: [ :stream | stream nextPutAll: 'a longer first version' ].
	SmalltalkCI forceNewFileNamed: path do: [ :stream | stream nextPutAll: 'second' ].
	SmalltalkCI readOnlyFileNamed: path do: [ :stream | contents := stream upToEnd ].
	self assert: contents equals: 'second' ]
		ensure: [ SmalltalkCI deleteFile: path ].
	self should: [ SmalltalkCI readOnlyFileNamed: path do: [ :stream | stream upToEnd ] ] raise: Error
