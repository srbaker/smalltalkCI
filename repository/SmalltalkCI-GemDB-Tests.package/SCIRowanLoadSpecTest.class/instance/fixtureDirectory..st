private
fixtureDirectory: aName
	"The directory of the fixture project aName, in the SmalltalkCI checkout these tests were loaded from"

	^ (Rowan projectNamed: 'SmalltalkCI') repositoryRootPath , '/tests/gemdb/' , aName