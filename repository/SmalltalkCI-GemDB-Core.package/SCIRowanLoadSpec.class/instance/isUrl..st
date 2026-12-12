private
isUrl: aString
	"A URL starts with its scheme, e.g. file: or https:"

	| colon |
	colon := aString indexOf: $:.
	^ colon > 1 and: [ ((aString copyFrom: 1 to: colon - 1) includes: $/) not ]