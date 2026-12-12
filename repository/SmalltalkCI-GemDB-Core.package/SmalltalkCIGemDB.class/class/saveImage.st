compatibility
saveImage
	"Do not commit. SmalltalkCIGemstone commits to keep the continuations of failed tests, which GemDB does not make (see SCIGemDBTestRunner); the topaz script decides whether to commit. Answer false: execution goes on"

	^ false
