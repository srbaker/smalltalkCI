instance creation
new
	"Behavior>>new does not send initialize on every platform"
	^ self basicNew initialize