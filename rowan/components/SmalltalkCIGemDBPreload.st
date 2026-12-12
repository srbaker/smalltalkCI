"Runs before smalltalkCI's packages compile on GemDB (the GemDB component's
 preload doit). The shared packages name globals that GemDB does not have, and
 GemStone does not compile a reference to an unbound name. Bind them in the
 project's symbol dictionary, SmalltalkCIGlobals:
 - STON and STONReaderError, to Rowan's own, which live in RowanKernel where
   DataCurator cannot see them;
 - the Metacello, Monticello and GLASS names (and a few test fixtures), to nil
   unless already bound: smalltalkCI asks Smalltalk for them before use, and
   SCIGemDBSmalltalk treats nil as absent;
 - Smalltalk, to nil until SmalltalkCIGemDBPostload binds it to the facade."

| globals symbolList rowanKernel |
globals := Rowan image newOrExistingSymbolDictionaryNamed: 'SmalltalkCIGlobals'.
symbolList := System myUserProfile symbolList.
rowanKernel := (AllUsers userWithId: 'SystemUser') symbolList
	detect: [ :each | each name = #RowanKernel ].
#( #STON #STONReaderError )
	do: [ :name | globals at: name put: (rowanKernel at: name) ].
#( #Smalltalk
   #Metacello #MetacelloProjectRegistration #Gofer #GsDeployer
   #MCHttpRepository #MCOrganizationDefinition #MCWorkingCopy
   #FileDirectory #ServerFileDirectory #BinaryOrTextFile #AnsiWriteStream
   #BreakpointTest #ObjectTest #SCIExcludedTests )
	do: [ :name |
		(symbolList resolveSymbol: name) ifNil: [ globals at: name put: nil ] ]
