# GemDB builds

smalltalkCI can build and test a Rowan project on GemDB, which is GemStone/S 64
4.0.0.a10 or later. Older products are refused. A GemDB build uses the
`GemDB64-<version>` platform, e.g. `GemDB64-4.0.0.a10`; the `GemStone64-*`
platform is a separate path and is unchanged.

There is no product download. smalltalkCI uses the product in `$GEMSTONE`, or
the one given with `--gemdb-PRODUCT=<dir>`. Each build makes its own stone
from the product's `bin/extent0.rowan3.dbf`, loads smalltalkCI into it through
Rowan (no Metacello, GLASS or GsDevKit), loads and tests your project, and
stops the stone when it ends, whether the build passed or failed.

## The project's spec

Load the project with `SCIRowanLoadSpec`. A relative `#specUrl` is resolved
against the directory of the `.smalltalk.ston` file, which should be the root
of the project's checkout:

```
SmalltalkCISpec {
  #loading : [
    SCIRowanLoadSpec {
      #specUrl : 'rowan/specs/MyProject.ston',
      #platforms : [ #gemdb ]
    }
  ],
  #testing : {
    #packages : [ 'MyProject-Tests' ]
  }
}
```

`#packages` and `#projects` name Rowan packages and projects. See
`tests/gemdb/fixture-project` for a complete example.

## Running a build

```
GEMSTONE=/path/to/GemStone64Bit4.0.0.a10-x86_64.Linux \
  /path/to/smalltalkCI/run.sh -s GemDB64-4.0.0.a10 .smalltalk.ston
```

or, with the product given explicitly:

```
/path/to/smalltalkCI/run.sh -s GemDB64-4.0.0.a10 \
  --gemdb-PRODUCT=/path/to/GemStone64Bit4.0.0.a10-x86_64.Linux .smalltalk.ston
```

The build exits 0 when the project loads and all its tests pass. It exits
non-zero when a test fails or errors, or when the project doesn't load (for
example a bad `#specUrl` or a compile error, with Rowan's message). The JUnit
XML report is written to the build folder (`_builds/<timestamp>/` under the
smalltalkCI checkout, or `_builds/` on CI) as `<spec #name>.xml`; without a
`#name` it is named after the platform, e.g. `GemDB64-4.0.0.a10.xml`.

## Tests

```
tests/all_tests.sh
GEMSTONE=/path/to/GemStone64Bit4.0.0.a10-x86_64.Linux tests/gemdb_integration.sh
```

`tests/gemdb_integration.sh` starts real stones, so it is not part of
`tests/all_tests.sh`.
