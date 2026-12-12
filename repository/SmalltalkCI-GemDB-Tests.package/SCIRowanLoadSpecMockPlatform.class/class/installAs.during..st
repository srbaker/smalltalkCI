support
installAs: aPlatformSymbol during: aBlock
	platformSymbol := aPlatformSymbol.
	stdout := WriteStream on: String new.
	^ self installDuring: aBlock