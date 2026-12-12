helpers
failAndQuit: aString
	"Prints and persists an internal failure for debugging purposes"
	| message |
	<haltOrBreakpointForTesting> "Skip method in Pharo linter"
	
	message := aString, (String with: Character cr with: Character cr), 'To inspect this error, open the image in the "', self platformClass imagePath, '" directory.'.
	self
		printErrorToStdout: message;
		saveAndQuitImage;
		halt