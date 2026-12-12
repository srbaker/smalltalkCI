accessing
at: aKey ifPresent: aBlock
	| value |
	value := self at: aKey ifAbsent: [ ^ nil ].
	^ aBlock value: value