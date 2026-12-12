accessing
at: aKey
	^ self at: aKey ifAbsent: [ self error: 'Global not found: ' , aKey asString ]