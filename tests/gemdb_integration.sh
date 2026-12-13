#!/bin/bash
################################################################################
# Integration tests for the GemDB path. They start real stones, so they need a
# GemDB 4.0.0.a10+ product in $GEMSTONE and are not part of all_tests.sh.
#
#   GEMSTONE=/path/to/GemStone64Bit4.0.0.a10-x86_64.Linux tests/gemdb_integration.sh
#
# They cover the stone lifecycle, loading smalltalkCI into a stone through its
# Rowan spec (and running smalltalkCI's own SUnit tests there), and ./run.sh
# builds of a fixture project end to end. Every stone runs in its own
# GEMSTONE_GLOBAL_DIR under _builds/ and is stopped by the run that started it.
# Set SCI_GEMDB_KEEP_DIR=true to keep the stones' directories and logs.
################################################################################

readonly BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly FIXTURES="${BASE}/tests/gemdb/fixtures"
readonly RUNS="${BASE}/_builds/gemdb_integration_$$"
readonly E2E_PROJECT="${BASE}/tests/gemdb/fixture-project"
# helpers.sh fixes BUILD_STATUS_FILE when it is sourced; point it into RUNS
# for the tests that call run_build directly.
export SMALLTALK_CI_BUILD="${RUNS}/run_build"
source "${BASE}/helpers.sh"
source "${BASE}/gemdb/run.sh"

if [[ -z "${GEMSTONE:-}" ]]; then
  echo "tests/gemdb_integration.sh needs \$GEMSTONE (GemDB 4.0.0.a10 or later)." 1>&2
  exit 1
fi
readonly PRODUCT="${GEMSTONE}"

config_colorful="false"

assert_contains() {
  if [[ "$1" != *"$2"* ]]; then
    fail "Expected '$1' to contain '$2'"
  fi
}

assert_not_contains() {
  if [[ "$1" == *"$2"* ]]; then
    fail "Expected '$1' not to contain '$2'"
  fi
}

# Succeed if gslist, run against <root>, lists a service named <name>.
is_listed() {
  local root="$1" name="$2"
  GEMSTONE_GLOBAL_DIR="${root}" "${PRODUCT}/bin/gslist" -clv 2>/dev/null \
    | awk -v name="${name}" '$NF == name { found = 1 } END { exit !found }'
}

assert_stopped() {
  local root="$1" stone="$2" ldi="$3"
  if is_listed "${root}" "${stone}"; then
    fail "Stone ${stone} should have been stopped"
  fi
  if is_listed "${root}" "${ldi}"; then
    fail "NetLDI ${ldi} should have been stopped"
  fi
}

# Create a stone, run <script> in topaz and stop the stone, the way run_build
# does: the stop happens in the EXIT trap. Prints the topaz output.
lifecycle() {
  local root="$1" stone="$2" ldi="$3" script="$4"
  (
    set -o errexit
    gemdb::stop_on_exit "${stone}" "${ldi}"
    gemdb::create_stone "${PRODUCT}" "${root}" "${stone}" "${ldi}" > /dev/null
    is_listed "${root}" "${stone}" || exit 101
    is_listed "${root}" "${ldi}" || exit 102
    gemdb::topaz "${stone}" "${script}"
  )
}

oneTimeSetUp() {
  mkdir -p "${RUNS}"
  printf 'run\n3+4\n%%\n' > "${RUNS}/sum.tpz"
  printf 'run\nnil fooBarBaz\n%%\nrun\n6*7\n%%\n' > "${RUNS}/error.tpz"
  # Stop the load stone however the script ends, then let shunit2 clean up.
  trap 'load_stone_stop; _shunit_cleanup EXIT' 0
  load_stone_start
}

oneTimeTearDown() {
  local locks build

  load_stone_stop
  if [[ "${SCI_GEMDB_KEEP_DIR:-false}" == true ]]; then
    echo "Keeping ${RUNS} and the end-to-end build folders." 1>&2
    return
  fi

  # Never delete the root of a service that is still running: its lock files
  # are the only way to stop it by name.
  for locks in $(find "${RUNS}" -type d -name locks); do
    if GEMSTONE_GLOBAL_DIR="$(dirname "${locks}")" "${PRODUCT}/bin/gslist" \
        -clv > /dev/null 2>&1; then
      echo "Keeping ${RUNS}: a service is still running in $(dirname "${locks}")" 1>&2
      return
    fi
  done
  # Remove the build folders run.sh made for the end-to-end cases.
  for build in "${RUNS}"/e2e/*/build; do
    [[ -f "${build}" ]] || continue
    build="$(cat "${build}")"
    [[ "${build}" == "${BASE}/_builds/"* ]] || continue
    for locks in $(find "${build}" -type d -name locks); do
      if GEMSTONE_GLOBAL_DIR="$(dirname "${locks}")" "${PRODUCT}/bin/gslist" \
          -clv > /dev/null 2>&1; then
        echo "Keeping ${build}: a service is still running in it" 1>&2
        continue 2
      fi
    done
    rm -rf "${build}"
  done
  rm -rf "${RUNS}"
}

test_stone_lifecycle() {
  local root="${RUNS}/lifecycle"
  local stone="smalltalkci_lc_$$" ldi="smalltalkci_lc_ldi_$$"
  local output status=0

  output="$(lifecycle "${root}" "${stone}" "${ldi}" "${RUNS}/sum.tpz" 2>&1)" \
    || status=$?
  assertEquals "topaz should succeed: ${output}" 0 "${status}"
  if ! grep -qx "7" <<< "${output}"; then
    fail "topaz should print 7, got: ${output}"
  fi
  assert_stopped "${root}" "${stone}" "${ldi}"
}

test_stone_stopped_on_topaz_error() {
  local root="${RUNS}/error"
  local stone="smalltalkci_err_$$" ldi="smalltalkci_err_ldi_$$"
  local output status=0

  output="$(lifecycle "${root}" "${stone}" "${ldi}" "${RUNS}/error.tpz" 2>&1)" \
    || status=$?
  assertNotEquals "topaz error should fail the run: ${output}" 0 "${status}"
  assertNotEquals "stone should have started: ${output}" 101 "${status}"
  assert_contains "${output}" "fooBarBaz"
  if grep -qx "42" <<< "${output}"; then
    fail "topaz should stop at the first error"
  fi
  assert_stopped "${root}" "${stone}" "${ldi}"
}

test_two_concurrent_stones() {
  local stone_a="smalltalkci_a_$$" ldi_a="smalltalkci_a_ldi_$$"
  local stone_b="smalltalkci_b_$$" ldi_b="smalltalkci_b_ldi_$$"
  local pid_a pid_b status_a=0 status_b=0

  lifecycle "${RUNS}/a" "${stone_a}" "${ldi_a}" "${RUNS}/sum.tpz" \
    > "${RUNS}/a.out" 2>&1 &
  pid_a=$!
  lifecycle "${RUNS}/b" "${stone_b}" "${ldi_b}" "${RUNS}/sum.tpz" \
    > "${RUNS}/b.out" 2>&1 &
  pid_b=$!
  wait "${pid_a}" || status_a=$?
  wait "${pid_b}" || status_b=$?

  assertEquals "run a should succeed: $(cat "${RUNS}/a.out")" 0 "${status_a}"
  assertEquals "run b should succeed: $(cat "${RUNS}/b.out")" 0 "${status_b}"
  grep -qx "7" "${RUNS}/a.out" || fail "run a should print 7"
  grep -qx "7" "${RUNS}/b.out" || fail "run b should print 7"
  assert_stopped "${RUNS}/a" "${stone_a}" "${ldi_a}"
  assert_stopped "${RUNS}/b" "${stone_b}" "${ldi_b}"
}

test_create_stone_refuses_used_root() {
  local root="${RUNS}/dup"
  local stone="smalltalkci_dup_$$" ldi="smalltalkci_dup_ldi_$$"
  local output status=0

  output="$(
    set -o errexit
    gemdb::stop_on_exit "${stone}" "${ldi}"
    gemdb::create_stone "${PRODUCT}" "${root}" "${stone}" "${ldi}" > /dev/null
    # A second run in the same root must fail before starting anything and
    # leave the first stone alone.
    if (gemdb::create_stone "${PRODUCT}" "${root}" "${stone}_2" "${ldi}_2" \
          > /dev/null 2>&1); then
      echo "reusing a root should have failed"
      exit 1
    fi
    is_listed "${root}" "${stone}" || { echo "first stone was stopped"; exit 1; }
    if is_listed "${root}" "${stone}_2"; then
      echo "second stone was started"
      exit 1
    fi
  )" || status=$?
  assertEquals "${output}" 0 "${status}"
  assert_stopped "${root}" "${stone}" "${ldi}"
}

# Print the "<stone> <root>" that a build reported creating.
reported_stone() {
  sed -e $'s/\e\\[[0-9;]*m//g' <<< "$1" \
    | sed -n 's/^Creating GemDB stone \([A-Za-z0-9_]*\) in \(.*\)\.\.\.$/\1 \2/p' \
    | head -n 1
}

test_run_build_stops_stone() {
  local output status=0 stone root

  output="$(
    export SMALLTALK_CI_HOME="${BASE}" SCIII_BUILD="${SMALLTALK_CI_BUILD}"
    config_ston="${E2E_PROJECT}/.smalltalk.ston"
    mkdir -p "${SMALLTALK_CI_BUILD}"
    run_build --gemdb-PRODUCT="${PRODUCT}" 2>&1
  )" || status=$?
  assertEquals "run_build should succeed: ${output}" 0 "${status}"
  assertEquals "run_build should report success" "[success]" \
    "$(cat "${BUILD_STATUS_FILE}" 2>/dev/null)"
  read -r stone root <<< "$(reported_stone "${output}")"
  assertNotNull "run_build should report its stone: ${output}" "${stone}"
  assert_contains "${root}" "${RUNS}/run_build/"
  is_file "${root}/log/${stone}.log" || fail "the stone should have run in ${root}"
  assert_stopped "${root}" "${stone}" "${stone/smalltalkci_/smalltalkci_ldi_}"
}

test_run_sh_stops_stone_after_failure() {
  local output status=0 stone root

  # The project's spec loads and tests nothing, so smalltalkCI fails the build
  # ("No tests were executed"). The EXIT trap must still stop the stone.
  output="$(
    cd "${FIXTURES}/project"
    env -u SMALLTALK_CI_HOME "${BASE}/run.sh" --no-color --no-tracking \
      -s GemDB64-4.0.0.a10 --gemdb-PRODUCT="${PRODUCT}" smalltalk.ston 2>&1
  )" || status=$?
  assertNotEquals "${output}" 0 "${status}"
  assert_contains "${output}" "Starting GemDB build"
  assert_contains "${output}" "No tests were executed"
  read -r stone root <<< "$(reported_stone "${output}")"
  assertNotNull "run.sh should report its stone: ${output}" "${stone}"
  is_file "${root}/log/${stone}.log" || fail "the stone should have run in ${root}"
  assert_stopped "${root}" "${stone}" "${stone/smalltalkci_/smalltalkci_ldi_}"
  # Remove the build folder, unless a service is still running from it.
  if [[ "${root}" == "${BASE}/_builds/"* ]] \
      && ! GEMSTONE_GLOBAL_DIR="${root}" "${PRODUCT}/bin/gslist" -clv > /dev/null 2>&1; then
    rm -rf "$(dirname "${root}")"
  fi
}

test_run_sh_rejects_old_product() {
  local output status=0 before build

  before="$(ls "${BASE}/_builds")"
  output="$(
    cd "${FIXTURES}/project"
    env -u SMALLTALK_CI_HOME "${BASE}/run.sh" --no-color --no-tracking \
      -s GemDB64-4.0.0.a10 --gemdb-PRODUCT="${FIXTURES}/4.0.0.a9" smalltalk.ston 2>&1
  )" || status=$?
  # Remove the (empty) build folder run.sh made.
  for build in $(ls "${BASE}/_builds"); do
    if ! grep -qx "${build}" <<< "${before}"; then
      rmdir "${BASE}/_builds/${build}" 2>/dev/null || true
    fi
  done
  assertNotEquals "${output}" 0 "${status}"
  assert_contains "${output}" "GemDB 4.0.0.a10 or later required, found 4.0.0.a9"
  if [[ "${output}" == *"Creating GemDB stone"* ]]; then
    fail "No stone should be created for an old product"
  fi
}

################################################################################
# smalltalkCI loaded into a stone through its Rowan spec, with
# gemdb/load-smalltalkci.tpz, the way GemDB builds load it. oneTimeSetUp starts
# one stone for these tests and loads smalltalkCI with its tests into it.
################################################################################

readonly LOAD_STONE="sci_load_$$"
readonly LOAD_LDI="sci_load_ldi_$$"
readonly LOAD_ROOT="${RUNS}/load"
readonly LOAD_SPEC_DIR="${BASE}/rowan/specs"
LOAD_STONE_PID=""
LOAD_LDI_PID=""
LOAD_STATUS=""

# Start the load stone and load smalltalkCI and its tests into it, committed.
# Sets LOAD_STATUS to the load's exit status.
load_stone_start() {
  LOAD_STATUS=1
  if ! (gemdb::create_stone "${PRODUCT}" "${LOAD_ROOT}" "${LOAD_STONE}" \
        "${LOAD_LDI}") > "${RUNS}/load-stone.out" 2>&1; then
    echo "Could not start stone ${LOAD_STONE}:" 1>&2
    cat "${RUNS}/load-stone.out" 1>&2
  fi
  # create_stone ran in a subshell; find what it started.
  LOAD_STONE_PID="$(GEMSTONE_GLOBAL_DIR="${LOAD_ROOT}" \
    gemdb::service_pid Stone "${LOAD_STONE}")"
  LOAD_LDI_PID="$(GEMSTONE_GLOBAL_DIR="${LOAD_ROOT}" \
    gemdb::service_pid Netldi "${LOAD_LDI}")"
  [[ -n "${LOAD_STONE_PID}" ]] || return 0
  load_smalltalkci "file:${LOAD_SPEC_DIR}/SmalltalkCI-Tests.ston" \
    > "${LOAD_ROOT}/log/load.out"
  LOAD_STATUS=$?
  if [[ "${LOAD_STATUS}" != 0 ]]; then
    cat "${LOAD_ROOT}/log/load.out"
  fi
}

# Stop the load stone and its NetLDI, if this script started them.
load_stone_stop() {
  GEMDB_STONE_PID="${LOAD_STONE_PID}"
  GEMDB_LDI_PID="${LOAD_LDI_PID}"
  LOAD_STONE_PID=""
  LOAD_LDI_PID=""
  GEMSTONE_GLOBAL_DIR="${LOAD_ROOT}" gemdb::stop_stone "${LOAD_STONE}" "${LOAD_LDI}"
}

# Run the topaz commands on stdin in a DataCurator session of the load stone.
# Any Smalltalk error exits topaz with status 1.
load_topaz() {
  local script
  script="$(mktemp "${RUNS}/load-session.XXXXXX")"
  cat > "${script}"
  GEMSTONE_GLOBAL_DIR="${LOAD_ROOT}" gemdb::topaz "${LOAD_STONE}" "${script}" 2>&1
}

# Load smalltalkCI with the load script, the way the GemDB path does.
# The second argument is the directory containing the checkout (Rowan's
# projectsHome), by default this checkout's parent; the third is the topaz
# command run after the load, commit by default.
load_smalltalkci() {
  local spec_url="$1" projects_home="${2:-$(dirname "${BASE}")}"
  local finish="${3:-commit}"
  {
    SMALLTALK_CI_HOME="${BASE}" gemdb::load_smalltalkci_script \
      "${spec_url}" "${projects_home}"
    printf '%s\n' "${finish}"
  } | load_topaz
}

# Evaluate a Smalltalk expression answering a String and print that String.
load_eval() {
  local output
  output="$(printf 'run\nGsFile stdout nextPutAll: %s; lf; nextPutAll: %s; lf; nextPutAll: %s; lf.\n%%\n' \
    "'SCIOUT-BEGIN'" "($1)" "'SCIOUT-END'" | load_topaz)" \
    || { echo "${output}"; return 1; }
  sed -n '/^SCIOUT-BEGIN$/,/^SCIOUT-END$/{/^SCIOUT-/d;p}' <<< "${output}"
}

# Copy this checkout's Rowan project to a directory of its own, to change it.
load_copy_checkout() {
  local checkout="${LOAD_ROOT}/copies/$1"
  mkdir -p "${checkout}"
  cp -R "${BASE}/rowan" "${BASE}/repository" "${checkout}/"
  echo "${checkout}"
}

test_smalltalkci_loads_via_rowan() {
  local packages package
  assertEquals "load exit status" 0 "${LOAD_STATUS}"
  packages="$(load_eval "(((Rowan projectNamed: 'SmalltalkCI') packageNames asSortedCollection) inject: '' into: [ :all :each | all, each, (String with: Character lf) ])")"
  for package in SmalltalkCI-Core SmalltalkCI-GemStone-Core SmalltalkCI-GemDB-Core \
      SmalltalkCI-Tests SmalltalkCI-GemStone-Tests SmalltalkCI-GemDB-Tests; do
    assert_contains "${packages}" "${package}"
  done
  # SmalltalkCI-Excluded-Tests extends Object, so it is left out.
  assert_not_contains "${packages}" "SmalltalkCI-Excluded-Tests"
}

test_load_leaves_no_warnings() {
  local warnings
  assertEquals "load exit status" 0 "${LOAD_STATUS}"
  warnings="$(grep '^SmalltalkCI load warning:' "${LOAD_ROOT}/log/load.out")"
  assertEquals "warnings during load" "" "${warnings}"
}

test_bad_spec_url_fails_loudly() {
  local output status=0
  output="$(load_smalltalkci "file:${LOAD_SPEC_DIR}/NoSuchSpec.ston")" || status=$?
  assertNotEquals "exit status for a bad spec URL" 0 "${status}"
  # The error names the spec.
  assert_contains "${output}" "NoSuchSpec.ston"
}

test_load_reports_and_resumes_warnings() {
  local checkout output status=0
  checkout="$(load_copy_checkout smalltalkCI-warning)"
  printf ".\nWarning signal: 'sciTestWarning'.\n" \
    >> "${checkout}/rowan/components/SmalltalkCIGemDBPreload.st"
  output="$(load_smalltalkci "file:${checkout}/rowan/specs/SmalltalkCI.ston" \
    "$(dirname "${checkout}")" abort)" || status=$?
  assertEquals "exit status for a load with a warning: ${output}" 0 "${status}"
  # The warning is reported and the load goes on.
  assert_contains "${output}" "SmalltalkCI load warning: sciTestWarning"
  assert_contains "${output}" "SmalltalkCI loaded"
}

test_compile_error_fails_loudly() {
  local checkout output status=0
  checkout="$(load_copy_checkout smalltalkCI-broken)"
  printf 'accessing\nbroken\n\t^ sciNoSuchVariable' > \
    "${checkout}/repository/SmalltalkCI-GemDB-Core.package/SCIGemDBSmalltalk.class/instance/broken.st"
  output="$(load_smalltalkci "file:${checkout}/rowan/specs/SmalltalkCI.ston" \
    "$(dirname "${checkout}")" abort)" || status=$?
  assertNotEquals "exit status for a compile error" 0 "${status}"
  # The error names the undefined variable.
  assert_contains "${output}" "sciNoSuchVariable"
}

# Every test of smalltalkCI passes on GemDB, except those that
# SCIGemDBTestExclusions excludes (with a reason).
test_smalltalkci_tests_pass() {
  local results failing
  assertEquals "load exit status" 0 "${LOAD_STATUS}"
  results="$(load_eval "SCIGemDBTestExclusions runProjectTestsReport")"
  echo "${results}" | grep '^TOTAL\|^EXCLUDED'
  assert_contains "${results}" "TOTAL"
  failing="$(sed -n 's/^\(FAIL\|ERROR\) //p' <<< "${results}")"
  assertEquals "failures and errors" "" "${failing}"
}

################################################################################
# End to end: ./run.sh on the fixture project, with a real stone.
################################################################################

# Run ./run.sh on the fixture project's smalltalkCI spec <spec> once, and keep
# what it did under ${RUNS}/e2e/<case>: its output, exit status, stone, stone
# root and build folder. Later calls for the same case reuse the first run.
# Builds run with --no-color unless <color> is "color".
e2e_build() {
  local case="$1" spec="$2" color="${3:-}"
  local dir="${RUNS}/e2e/${case}"
  local output status=0 stone root
  local color_option="--no-color"

  [[ "${color}" == color ]] && color_option=""

  if [[ -f "${dir}/status" ]]; then
    return 0
  fi
  mkdir -p "${dir}"
  output="$(
    cd "${E2E_PROJECT}"
    env -u SMALLTALK_CI_HOME "${BASE}/run.sh" ${color_option} --no-tracking \
      -s GemDB64-4.0.0.a10 --gemdb-PRODUCT="${PRODUCT}" "${spec}" 2>&1
  )" || status=$?
  printf '%s\n' "${output}" > "${dir}/output"
  read -r stone root <<< "$(reported_stone "${output}")"
  echo "${stone}" > "${dir}/stone"
  echo "${root}" > "${dir}/root"
  if [[ -n "${root}" ]]; then
    dirname "${root}" > "${dir}/build"
  else
    : > "${dir}/build"
  fi
  echo "${status}" > "${dir}/status"
}

e2e() {
  cat "${RUNS}/e2e/$1/$2"
}

# Print the path of the JUnit XML that the build of <case> wrote as <name>.xml.
e2e_xml_file() {
  echo "$(e2e "$1" build)/$2.xml"
}

# Fail unless the build of <case> wrote <name>.xml. Run it in the test's own
# shell, not in $(...), so that the failure counts.
assert_xml_written() {
  if [[ ! -f "$(e2e_xml_file "$1" "$2")" ]]; then
    fail "No JUnit XML at $(e2e_xml_file "$1" "$2"): $(e2e "$1" output)"
    return 1
  fi
}

# Print the <testcase> element of <xml> for the test <selector>. The reporter
# ends lines with CR, as it does on Pharo; read those as line ends.
xml_testcase_element() {
  tr '\r' '\n' <<< "$1" | awk -v name="name=\"$2\"" '
    /<testcase / && index($0, name) { found = 1 }
    found { print }
    found && /<\/testcase>/ { exit }'
}

# Fail unless <xml> records the test <selector> with result <kind>: failure,
# error or pass.
assert_testcase_result() {
  local xml="$1" selector="$2" kind="$3" element
  element="$(xml_testcase_element "${xml}" "${selector}")"
  if [[ -z "${element}" ]]; then
    fail "No testcase ${selector} in: ${xml}"
  elif [[ "${kind}" == pass ]]; then
    if [[ "${element}" == *"<failure "* || "${element}" == *"<error "* ]]; then
      fail "Expected test ${selector} to pass: ${element}"
    fi
  elif [[ "${element}" != *"<${kind} "* ]]; then
    fail "Expected test ${selector} to be recorded as a ${kind}: ${element}"
  fi
}

test_e2e_green() {
  local xml

  e2e_build green .smalltalk.ston
  assertEquals "a passing project should exit 0: $(e2e green output)" \
    0 "$(e2e green status)"
  assert_xml_written green SCIFixtureProject-green || return
  xml="$(cat "$(e2e_xml_file green SCIFixtureProject-green)")"
  assert_contains "${xml}" 'tests="2" failures="0" errors="0"'
  assert_testcase_result "${xml}" testAddition pass
  assert_testcase_result "${xml}" testString pass
  assertEquals "final build status" "[success]" \
    "$(cat "$(e2e green build)/build_status.txt" 2>/dev/null)"
}

test_e2e_green_in_color() {
  # The default build, as a user runs it: colored output on.
  e2e_build green_color .smalltalk.ston color
  assertEquals "a passing project should exit 0 in color: $(e2e green_color output)" \
    0 "$(e2e green_color status)"
  assert_contains "$(e2e green_color output)" $'\e[1m'
}

test_e2e_red() {
  local xml

  e2e_build red red.smalltalk.ston
  assertNotEquals "a failing project should exit non-zero: $(e2e red output)" \
    0 "$(e2e red status)"
  assert_xml_written red SCIFixtureProject-red || return
  xml="$(cat "$(e2e_xml_file red SCIFixtureProject-red)")"
  assert_contains "${xml}" 'tests="4" failures="1" errors="1"'
  assert_testcase_result "${xml}" testFailure failure
  assert_testcase_result "${xml}" testError error
  assert_testcase_result "${xml}" testAddition pass
  assert_testcase_result "${xml}" testString pass
  assert_contains "${xml}" 'classname="Fixture.Failing.FixtureFailingTest"'
}

test_e2e_load_error_is_red() {
  e2e_build bad_spec_url bad-spec-url.smalltalk.ston
  assertNotEquals "a bad #specUrl should exit non-zero: $(e2e bad_spec_url output)" \
    0 "$(e2e bad_spec_url status)"
  # Rowan's message names the spec it could not read.
  assert_contains "$(e2e bad_spec_url output)" "Could not read the Rowan load spec"
  assert_contains "$(e2e bad_spec_url output)" "NoSuchFixtureSpec.ston"
  if [[ -f "$(e2e_xml_file bad_spec_url SCIFixtureProject-bad-spec-url)" ]]; then
    fail "nothing should be tested when the load fails"
  fi
}

test_e2e_stone_stopped() {
  local case stone root

  e2e_build green .smalltalk.ston
  e2e_build red red.smalltalk.ston
  e2e_build bad_spec_url bad-spec-url.smalltalk.ston
  e2e_build green_color .smalltalk.ston color
  for case in green red bad_spec_url green_color; do
    stone="$(e2e "${case}" stone)"
    root="$(e2e "${case}" root)"
    assertNotNull "the ${case} build should report its stone: $(e2e "${case}" output)" \
      "${stone}"
    is_file "${root}/log/${stone}.log" \
      || fail "the ${case} stone should have run in ${root}"
    assert_stopped "${root}" "${stone}" "${stone/smalltalkci_/smalltalkci_ldi_}"
  done
}

source "${BASE}/lib/shunit2"
