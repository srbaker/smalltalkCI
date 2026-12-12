"Runs after smalltalkCI's packages load on GemDB (the GemDB component's
 postload doit): bind Smalltalk, which SmalltalkCIGemDBPreload bound to nil so
 the shared packages compile, to the SCIGemDBSmalltalk facade."

SCIGemDBSmalltalk install
