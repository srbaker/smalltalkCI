folding
newTravisID
	"Random and image-specific identifier for Travis folds: two random bytes from 1 to 255 in lowercase hex, as (ByteArray with: (r nextInt: 255) with: (r nextInt: 255)) hex, written out because not every platform has Random>>nextInt: and ByteArray>>hex"
	| r digits stream |
	r := Random new.
	digits := '0123456789abcdef'.
	stream := WriteStream on: (String new: 4).
	2 timesRepeat: [
		| byte |
		byte := (r next * 255) truncated + 1.
		stream
			nextPut: (digits at: byte // 16 + 1);
			nextPut: (digits at: byte \\ 16 + 1) ].
	^ stream contents