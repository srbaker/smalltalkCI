private
load: aSpec from: aFixtureName
	"Load aSpec for a SmalltalkCI build of the fixture project aFixtureName, on a #gemdb platform"

	| smalltalkCI |
	smalltalkCI := SmalltalkCI basicNew.
	smalltalkCI projectDirectory: (self fixtureDirectory: aFixtureName).
	SCIRowanLoadSpecMockPlatform installAs: #gemdb during: [ aSpec loadProjectOn: smalltalkCI ]