running
setUp
	GsFile createServerDirectory: self fixtureDirectory.
	SmalltalkCI
		forceNewFileNamed: self fixtureSpecPath
		do: [ :stream | stream nextPutAll: 'SmalltalkCISpec {
  #name : ''sciGemDBFixture'',
  #testing : { #classes : [ #SCIGemDBFixtureTest ] }
}' ]
