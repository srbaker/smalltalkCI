testing
testAtIfAbsentTreatsPlaceholderAsAbsent
	self assert: (facade at: #Metacello ifAbsent: [ #absent ]) == #absent