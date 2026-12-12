testing
testOrganizationCategories
	| categories |
	categories := facade organization categories.
	self assert: (categories includes: 'SmalltalkCI-Core').
	self assert: (categories includes: 'SmalltalkCI-GemDB-Tests')