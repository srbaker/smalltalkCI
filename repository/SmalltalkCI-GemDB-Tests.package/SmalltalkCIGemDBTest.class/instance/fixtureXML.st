private
fixtureXML
	^ SmalltalkCI readOnlyFileNamed: self fixtureXMLPath do: [ :stream | stream upToEnd ]
