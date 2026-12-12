private
classesDo: aBlock
	"Evaluate aBlock with each class bound in the session's symbol list that has a category"

	self symbolList do: [ :dictionary |
		dictionary valuesDo: [ :each |
			(each isBehavior and: [ each category notNil ])
				ifTrue: [ aBlock value: each ] ] ]