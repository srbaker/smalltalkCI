resolving
specUrlIn: aProjectDirectory
	"Answer the URL Rowan reads the load spec from: specUrl as is if it is a URL, a file: URL if it is an absolute path, and a file: URL in aProjectDirectory if it is a relative path"

	(self isUrl: self specUrl) ifTrue: [ ^ self specUrl ].
	^ 'file:' , (self path: self specUrl in: aProjectDirectory)