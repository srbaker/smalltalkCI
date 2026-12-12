running
runClasses: aCollectionOfClasses spec: aSCISpec
  | suite classes |
  suite := TestSuite named: aSCISpec name.
  classes := (aCollectionOfClasses
    select: [ :each | (each == TestCase or: [ each inheritsFrom: TestCase ]) and: [ each isAbstract not ] ])
      asSortedCollection: [ :a :b | a name <= b name ].
  classes
    do: [ :each | suite addTests: each buildSuiteFromSelectors tests ].
  ^ self runSuite: suite spec: aSCISpec