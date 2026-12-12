#!/bin/bash
################################################################################
# Loads smalltalkCI into a fresh GemDB 4.0 (a10+) Rowan stone through its Rowan
# spec (gemdb/load-smalltalkci.tpz) and runs its SUnit tests there.
#
# Needs $GEMSTONE pointing at a GemDB 4.0.0.a10+ product that ships
# bin/extent0.rowan3.dbf; skipped otherwise. Each run creates its own stone
# (sci_load_<pid>) in its own GEMSTONE_GLOBAL_DIR (a temporary directory, or
# $SCI_GEMDB_TEST_DIR if set) and stops only that stone. Set
# SCI_GEMDB_KEEP_DIR=true to keep the directory (logs, load transcript).
################################################################################

readonly BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

readonly STONE="sci_load_$$"
readonly SPEC_DIR="${BASE}/rowan/specs"
GEMDB_ROOT=""
STONE_STARTED=false
LOAD_STATUS=""

# Tests that still fail on GemDB until the GemDB platform class provides the
# author (SmalltalkCIGemstone class>>getAuthor asks MCPlatformSupport, and
# every SmalltalkCI instance asks for it), Rowan-based package lookup, file
# I/O, newLine, and error serialization without DebuggerLogEntry. Each one
# listed here may fail; any other failure fails test_smalltalkci_tests_pass.
readonly PENDING_PLATFORM_CLASS="
SCICustomScriptTest>>testFileInFrom -- file I/O
SCIMetacelloLoadSpecTest>>testSimple -- author
SCITestReporterXMLTest>>testReportSuccess -- author, package lookup, error serialization
SmalltalkCISpecTest>>testFromFile -- file I/O
SmalltalkCITest>>testAppVeyorDetection -- author
SmalltalkCITest>>testClassesForCategories -- author
SmalltalkCITest>>testClassesForPackages -- author, package lookup
SmalltalkCITest>>testClassesInCategory -- author
SmalltalkCITest>>testClassesInPackage -- author, package lookup
SmalltalkCITest>>testClassesOfProjects -- author, package lookup
SmalltalkCITest>>testClassesWithCategoryNames -- author
SmalltalkCITest>>testClassesWithPackageNames -- author, package lookup
SmalltalkCITest>>testGitLabCIDetection -- author
SmalltalkCITest>>testNew -- author
SmalltalkCITest>>testNewTravisID -- author
SmalltalkCITest>>testResolveAllWith -- author
SmalltalkCITest>>testResolveWith -- author
SmalltalkCITest>>testTravisDetection -- author, file I/O
SmalltalkCITest>>testTravisFold -- author, newLine
"

gemdb::available() {
  [[ -n "${GEMSTONE:-}" && -f "${GEMSTONE}/bin/extent0.rowan3.dbf" ]]
}

gemdb::start_stone() {
  if [[ -n "${SCI_GEMDB_TEST_DIR:-}" ]]; then
    GEMDB_ROOT="${SCI_GEMDB_TEST_DIR}/${STONE}"
    mkdir -p "${GEMDB_ROOT}"
  else
    GEMDB_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/sci-gemdb-load.XXXXXX")"
  fi
  mkdir -p "${GEMDB_ROOT}/data" "${GEMDB_ROOT}/log" "${GEMDB_ROOT}/locks" \
    "${GEMDB_ROOT}/conf"
  "${GEMSTONE}/bin/copydbf" "${GEMSTONE}/bin/extent0.rowan3.dbf" \
    "${GEMDB_ROOT}/data/extent0.dbf" > "${GEMDB_ROOT}/log/copydbf.log" 2>&1 \
    || return 1
  chmod u+w "${GEMDB_ROOT}/data/extent0.dbf"
  cat > "${GEMDB_ROOT}/conf/${STONE}.conf" <<EOF
DBF_EXTENT_NAMES = ${GEMDB_ROOT}/data/extent0.dbf;
STN_TRAN_FULL_LOGGING = TRUE;
STN_TRAN_LOG_DIRECTORIES = ${GEMDB_ROOT}/data/;
STN_TRAN_LOG_SIZES = 100 MB;
KEYFILE = ${GEMSTONE}/sys/community.starter.key;
SHR_PAGE_CACHE_SIZE_KB = 131072;
EOF
  : > "${GEMDB_ROOT}/conf/system.conf"
  STONE_STARTED=true
  GEMSTONE_GLOBAL_DIR="${GEMDB_ROOT}" "${GEMSTONE}/bin/startstone" \
    -E "${GEMDB_ROOT}/conf/${STONE}.conf" -z "${GEMDB_ROOT}/conf/system.conf" \
    -l "${GEMDB_ROOT}/log/${STONE}.log" "${STONE}" \
    > "${GEMDB_ROOT}/log/startstone.log" 2>&1 || return 1
  GEMSTONE_GLOBAL_DIR="${GEMDB_ROOT}" "${GEMSTONE}/bin/waitstone" "${STONE}" \
    > /dev/null 2>&1
}

gemdb::stop_stone() {
  if [[ "${STONE_STARTED}" == true ]]; then
    GEMSTONE_GLOBAL_DIR="${GEMDB_ROOT}" "${GEMSTONE}/bin/stopstone" \
      "${STONE}" DataCurator swordfish > /dev/null 2>&1
    STONE_STARTED=false
  fi
  if [[ -n "${GEMDB_ROOT}" && "${SCI_GEMDB_KEEP_DIR:-false}" != true ]]; then
    rm -rf "${GEMDB_ROOT}"
  fi
}

# Run the topaz commands on stdin in a DataCurator session of the test stone.
# Any Smalltalk error exits topaz with status 1.
gemdb::topaz() {
  {
    printf 'set gemstone %s user DataCurator pass swordfish\n' "${STONE}"
    printf 'iferr 1 stk\niferr 2 exit 1\nlogin\n'
    cat
    printf 'logout\nexit 0\n'
  } | GEMSTONE_GLOBAL_DIR="${GEMDB_ROOT}" "${GEMSTONE}/bin/topaz" -l -q 2>&1
}

# Load smalltalkCI with the load script, the way the GemDB path does.
# The second argument is the directory containing the checkout (Rowan's
# projectsHome), by default this checkout's parent; the third is the topaz
# command run after the load, commit by default.
gemdb::load_smalltalkci() {
  local spec_url="$1" projects_home="${2:-$(dirname "${BASE}")}"
  local finish="${3:-commit}" script
  script="$(sed -e "s#@SPEC_URL@#${spec_url}#g" \
                -e "s#@PROJECTS_HOME@#${projects_home}#g" \
                "${BASE}/gemdb/load-smalltalkci.tpz")" || return 1
  printf '%s\n%s\n' "${script}" "${finish}" | gemdb::topaz
}

assert_contains() {
  local message="$1" haystack="$2" needle="$3"
  [[ "${haystack}" == *"${needle}"* ]] \
    || fail "${message}: expected to contain <${needle}>"
}

assert_not_contains() {
  local message="$1" haystack="$2" needle="$3"
  [[ "${haystack}" != *"${needle}"* ]] \
    || fail "${message}: expected not to contain <${needle}>"
}

# Evaluate a Smalltalk expression answering a String and print that String.
gemdb::eval() {
  local output
  output="$(printf 'run\nGsFile stdout nextPutAll: %s; lf; nextPutAll: %s; lf; nextPutAll: %s; lf.\n%%\n' \
    "'SCIOUT-BEGIN'" "($1)" "'SCIOUT-END'" | gemdb::topaz)" \
    || { echo "${output}"; return 1; }
  sed -n '/^SCIOUT-BEGIN$/,/^SCIOUT-END$/{/^SCIOUT-/d;p}' <<< "${output}"
}

oneTimeSetUp() {
  if ! gemdb::available; then
    echo "GEMSTONE does not point at a GemDB product with extent0.rowan3.dbf; skipping."
    startSkipping
    return
  fi
  trap gemdb::stop_stone EXIT
  if ! gemdb::start_stone; then
    echo "Could not start stone ${STONE}:"
    cat "${GEMDB_ROOT}"/log/*.log
    LOAD_STATUS=1
    return
  fi
  gemdb::load_smalltalkci "file:${SPEC_DIR}/SmalltalkCI-Tests.ston" \
    > "${GEMDB_ROOT}/log/load.out"
  LOAD_STATUS=$?
  if [[ "${LOAD_STATUS}" != 0 ]]; then
    cat "${GEMDB_ROOT}/log/load.out"
  fi
}

oneTimeTearDown() {
  gemdb::available && gemdb::stop_stone
}

test_smalltalkci_loads_via_rowan() {
  local packages
  assertEquals "load exit status" 0 "${LOAD_STATUS}"
  packages="$(gemdb::eval "(((Rowan projectNamed: 'SmalltalkCI') packageNames asSortedCollection) inject: '' into: [ :all :each | all, each, (String with: Character lf) ])")"
  for package in SmalltalkCI-Core SmalltalkCI-GemStone-Core SmalltalkCI-GemDB-Core \
      SmalltalkCI-Tests SmalltalkCI-GemStone-Tests SmalltalkCI-GemDB-Tests; do
    assert_contains "packages: ${packages}" "${packages}" "${package}"
  done
  assert_not_contains "SmalltalkCI-Excluded-Tests extends Object; left out" \
    "${packages}" "SmalltalkCI-Excluded-Tests"
}

test_load_leaves_no_warnings() {
  local warnings
  assertEquals "load exit status" 0 "${LOAD_STATUS}"
  warnings="$(grep '^SmalltalkCI load warning:' "${GEMDB_ROOT}/log/load.out")"
  assertEquals "warnings during load" "" "${warnings}"
}

test_bad_spec_url_fails_loudly() {
  local output status
  output="$(gemdb::load_smalltalkci "file:${SPEC_DIR}/NoSuchSpec.ston")"
  status=$?
  assertNotEquals "exit status for a bad spec URL" 0 "${status}"
  assert_contains "the error names the spec" "${output}" "NoSuchSpec.ston"
}

# Copy this checkout's Rowan project to a directory of its own, to change it.
gemdb::copy_checkout() {
  local checkout="${GEMDB_ROOT}/copies/$1"
  mkdir -p "${checkout}"
  cp -R "${BASE}/rowan" "${BASE}/repository" "${checkout}/"
  echo "${checkout}"
}

test_load_reports_and_resumes_warnings() {
  local checkout output status
  checkout="$(gemdb::copy_checkout smalltalkCI-warning)"
  printf ".\nWarning signal: 'sciTestWarning'.\n" \
    >> "${checkout}/rowan/components/SmalltalkCIGemDBPreload.st"
  output="$(gemdb::load_smalltalkci "file:${checkout}/rowan/specs/SmalltalkCI.ston" \
    "$(dirname "${checkout}")" abort)"
  status=$?
  assertEquals "exit status for a load with a warning: ${output}" 0 "${status}"
  assert_contains "the warning is reported" "${output}" \
    "SmalltalkCI load warning: sciTestWarning"
  assert_contains "the load goes on" "${output}" "SmalltalkCI loaded"
}

test_compile_error_fails_loudly() {
  local checkout output status
  checkout="$(gemdb::copy_checkout smalltalkCI-broken)"
  printf 'accessing\nbroken\n\t^ sciNoSuchVariable' > \
    "${checkout}/repository/SmalltalkCI-GemDB-Core.package/SCIGemDBSmalltalk.class/instance/broken.st"
  output="$(gemdb::load_smalltalkci "file:${checkout}/rowan/specs/SmalltalkCI.ston" \
    "$(dirname "${checkout}")" abort)"
  status=$?
  assertNotEquals "exit status for a compile error" 0 "${status}"
  assert_contains "the error names the undefined variable" "${output}" "sciNoSuchVariable"
}

test_smalltalkci_tests_pass() {
  local results failing unexpected test
  results="$(gemdb::eval "SCIGemDBTestExclusions runProjectTestsReport")"
  echo "${results}" | grep '^TOTAL\|^EXCLUDED'
  assert_contains "test run report: ${results}" "${results}" "TOTAL"
  failing="$(sed -n 's/^\(FAIL\|ERROR\) //p' <<< "${results}")"
  unexpected=""
  while read -r test; do
    [[ -z "${test}" ]] && continue
    grep -qF "${test} --" <<< "${PENDING_PLATFORM_CLASS}" \
      || unexpected="${unexpected} ${test}"
  done <<< "${failing}"
  while read -r test; do
    [[ -z "${test}" ]] && continue
    grep -qxF "${test%% --*}" <<< "${failing}" \
      || echo "Pending test now passes, remove it from PENDING_PLATFORM_CLASS: ${test}"
  done <<< "${PENDING_PLATFORM_CLASS}"
  assertEquals "unexpected failures and errors" "" "${unexpected}"
}

source "${BASE}/lib/shunit2"
