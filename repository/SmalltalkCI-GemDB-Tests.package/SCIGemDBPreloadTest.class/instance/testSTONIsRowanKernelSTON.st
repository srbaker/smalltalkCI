testing
testSTONIsRowanKernelSTON
	| rowanKernel |
	rowanKernel := (AllUsers userWithId: 'SystemUser') symbolList
		detect: [ :each | each name = #RowanKernel ].
	self assert: STON == (rowanKernel at: #STON).
	self assert: STONReaderError == (rowanKernel at: #STONReaderError).
	self assert: ((Smalltalk at: #STON) fromString: '[ 1 ]') = #( 1 )