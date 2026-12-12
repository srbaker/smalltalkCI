testing
testAbsoluteSpecUrlIsKept
	spec specUrl: '/elsewhere/rowan/specs/Foo.ston'.
	self assert: (spec specUrlIn: '/dir/to/project') = 'file:/elsewhere/rowan/specs/Foo.ston'.
	spec specUrl: 'file:/elsewhere/rowan/specs/Foo.ston'.
	self assert: (spec specUrlIn: '/dir/to/project') = 'file:/elsewhere/rowan/specs/Foo.ston'