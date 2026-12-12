private
rowanClassNamed: aSymbol
	"Rowan's load API lives in RowanTools and RowanKernel, which are in SystemUser's symbol list but not in other users'"

	^ (AllUsers userWithId: 'SystemUser') symbolList objectNamed: aSymbol