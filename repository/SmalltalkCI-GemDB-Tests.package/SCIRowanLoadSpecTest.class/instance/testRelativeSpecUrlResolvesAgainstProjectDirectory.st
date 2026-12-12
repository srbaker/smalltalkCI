testing
testRelativeSpecUrlResolvesAgainstProjectDirectory
	spec specUrl: 'rowan/specs/Foo.ston'.
	self assert: (spec specUrlIn: '/dir/to/project') = 'file:/dir/to/project/rowan/specs/Foo.ston'.
	self assert: (spec specUrlIn: '/dir/to/project/') = 'file:/dir/to/project/rowan/specs/Foo.ston'