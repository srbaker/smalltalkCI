testing
testDefaultProjectsHome
	"Rowan reads the project from projectsHome/projectAlias: by default the project directory's parent and the project directory's name, so a checkout under any name loads"

	self assert: (spec projectsHomeIn: '/dir/to/project') = '/dir/to'.
	self assert: (spec projectsHomeIn: '/dir/to/project/') = '/dir/to'.
	self assert: (spec projectAliasIn: '/dir/to/project') = 'project'.
	self assert: (spec projectAliasIn: '/dir/to/project/') = 'project'