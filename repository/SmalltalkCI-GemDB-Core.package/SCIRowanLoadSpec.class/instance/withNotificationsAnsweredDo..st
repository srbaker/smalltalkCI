private
withNotificationsAnsweredDo: aBlock
	"Answer the notifications a Rowan load raises rather than leave them to whatever handles them further out, the way gemdb/load-smalltalkci.tpz loads smalltalkCI itself: keep the checkout's revision as it is, run class initializers, delete classes that left the project, and print and resume any Warning so that an unattended build neither halts nor hides it. Errors are not handled: they fail the load with Rowan's message."

	^ [ [ [ [ aBlock value ]
		on: (self rowanClassNamed: #RwAllowChangeRepositoryRevisionOnResolveNotification)
		do: [ :ex | ex resume: false ] ]
		on: (self rowanClassNamed: #RwExecuteClassInitializeMethodsAfterLoadNotification)
		do: [ :ex | ex resume: true ] ]
		on: (self rowanClassNamed: #RwDeleteClassFromSystemNotification)
		do: [ :ex | ex resume: true ] ]
		on: Warning
		do: [ :ex |
			SmalltalkCI printWarningToStdout: 'Rowan load warning: ' , ex description.
			ex resume: true ]