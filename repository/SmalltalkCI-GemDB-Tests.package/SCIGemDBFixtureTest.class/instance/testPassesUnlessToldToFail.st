testing
testPassesUnlessToldToFail
	self deny: (SessionTemps current at: #SCIGemDBFixtureShouldFail ifAbsent: [ false ])
