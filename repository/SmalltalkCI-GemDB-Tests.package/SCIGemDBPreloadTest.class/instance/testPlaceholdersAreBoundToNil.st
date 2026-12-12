testing
testPlaceholdersAreBoundToNil
	| globals |
	globals := System myUserProfile symbolList objectNamed: #SmalltalkCIGlobals.
	#( #Metacello #MetacelloProjectRegistration #Gofer #GsDeployer #MCHttpRepository #MCOrganizationDefinition #MCWorkingCopy #FileDirectory #ServerFileDirectory #BinaryOrTextFile #AnsiWriteStream #BreakpointTest #ObjectTest #SCIExcludedTests )
		do: [ :name |
			self assert: (globals includesKey: name).
			self assert: (globals at: name) isNil ]