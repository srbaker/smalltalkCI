compatibility
timeToRun: aBlock
	"BlockClosure>>timeToRun returns Duration in Pharo. This is Time class>>millisecondsToRun:, which not every platform has"
	| start |
	start := Time millisecondClockValue.
	aBlock value.
	^ Time millisecondClockValue - start