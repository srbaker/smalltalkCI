#!/bin/bash
################################################################################
# Integration tests for the GemDB path. They start real stones, so they need a
# GemDB 4.0.0.a10+ product in $GEMSTONE and are not part of all_tests.sh.
#
#   GEMSTONE=/path/to/GemStone64Bit4.0.0.a10-x86_64.Linux tests/gemdb_integration.sh
################################################################################

readonly BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly FIXTURES="${BASE}/tests/gemdb/fixtures"
readonly RUNS="${BASE}/_builds/gemdb_integration_$$"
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
}

oneTimeTearDown() {
  local locks

  # Never delete the root of a service that is still running: its lock files
  # are the only way to stop it by name.
  for locks in $(find "${RUNS}" -type d -name locks); do
    if GEMSTONE_GLOBAL_DIR="$(dirname "${locks}")" "${PRODUCT}/bin/gslist" \
        -clv > /dev/null 2>&1; then
      echo "Keeping ${RUNS}: a service is still running in $(dirname "${locks}")" 1>&2
      return
    fi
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
  sed -n 's/^Creating GemDB stone \([A-Za-z0-9_]*\) in \(.*\)\.\.\.$/\1 \2/p' \
    <<< "$1" | head -n 1
}

test_run_build_stops_stone() {
  local output status=0 stone root

  output="$(
    export SMALLTALK_CI_BUILD="${RUNS}/run_build"
    mkdir -p "${SMALLTALK_CI_BUILD}"
    run_build --gemdb-PRODUCT="${PRODUCT}" 2>&1
  )" || status=$?
  assertEquals "run_build should succeed: ${output}" 0 "${status}"
  read -r stone root <<< "$(reported_stone "${output}")"
  assertNotNull "run_build should report its stone: ${output}" "${stone}"
  assert_contains "${root}" "${RUNS}/run_build/"
  is_file "${root}/log/${stone}.log" || fail "the stone should have run in ${root}"
  assert_stopped "${root}" "${stone}" "${stone/smalltalkci_/smalltalkci_ldi_}"
}

test_run_sh_stops_stone_after_failure() {
  local output status=0 stone root

  # The build stops after the stone lifecycle, so nothing reports a build
  # status and run.sh fails. The EXIT trap must still stop the stone.
  output="$(
    cd "${FIXTURES}/project"
    env -u SMALLTALK_CI_HOME "${BASE}/run.sh" --no-color --no-tracking \
      -s GemDB64-4.0.0.a10 --gemdb-PRODUCT="${PRODUCT}" smalltalk.ston 2>&1
  )" || status=$?
  assertNotEquals "${output}" 0 "${status}"
  assert_contains "${output}" "Starting GemDB build"
  assert_contains "${output}" "Build was unable to report final build status"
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

source "${BASE}/lib/shunit2"
