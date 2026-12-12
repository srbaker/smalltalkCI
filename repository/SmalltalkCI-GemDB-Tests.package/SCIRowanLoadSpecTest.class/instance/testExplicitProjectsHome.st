testing
testExplicitProjectsHome
	"With an explicit projectsHome Rowan reads the project from projectsHome/projectName, its own default; a relative projectsHome resolves against the project directory"

	spec projectsHome: '/projects/home'.
	self assert: (spec projectsHomeIn: '/dir/to/project') = '/projects/home'.
	self assert: (spec projectAliasIn: '/dir/to/project') isNil.
	spec projectsHome: 'deps'.
	self assert: (spec projectsHomeIn: '/dir/to/project') = '/dir/to/project/deps'