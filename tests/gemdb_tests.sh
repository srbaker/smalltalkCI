#!/bin/bash

readonly BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly FIXTURES="${BASE}/tests/gemdb/fixtures"
source "${BASE}/helpers.sh"
source "${BASE}/gemdb/run.sh"

assert_contains() {
  if [[ "$1" != *"$2"* ]]; then
    fail "Expected '$1' to contain '$2'"
  fi
}

setUp() {
  GEMDB_PRODUCT=""
}

test_product_dir_from_option() {
  local product_dir

  gemdb::parse_options --gemdb-PRODUCT="${FIXTURES}/4.0.0.a10"
  product_dir="$(GEMSTONE="${FIXTURES}/3.7.5" gemdb::product_dir)"
  assertEquals "${FIXTURES}/4.0.0.a10" "${product_dir}"
}

test_product_dir_from_env() {
  local product_dir

  gemdb::parse_options
  product_dir="$(GEMSTONE="${FIXTURES}/4.0.0" gemdb::product_dir)"
  assertEquals "${FIXTURES}/4.0.0" "${product_dir}"
}

test_product_dir_missing_fails() {
  local output

  gemdb::parse_options
  if output="$(unset GEMSTONE; gemdb::product_dir 2>&1)"; then
    fail "product_dir should fail without \$GEMSTONE or --gemdb-PRODUCT"
  fi
  assert_contains "${output}" "GEMSTONE"
  assert_contains "${output}" "--gemdb-PRODUCT"
}

test_parse_options_rejects_unknown_gemdb_option() {
  if (gemdb::parse_options --gemdb-FOO=bar 2>/dev/null); then
    fail "Unknown --gemdb-* options should be rejected"
  fi
}

test_check_version_accepts_a10() {
  gemdb::check_version "${FIXTURES}/4.0.0.a10" \
    || fail "4.0.0.a10 should be accepted"
}

test_check_version_accepts_4_0_0() {
  gemdb::check_version "${FIXTURES}/4.0.0" \
    || fail "4.0.0 should be accepted"
}

test_check_version_rejects_a9() {
  local output

  if output="$(gemdb::check_version "${FIXTURES}/4.0.0.a9" 2>&1)"; then
    fail "4.0.0.a9 should be rejected"
  fi
  assert_contains "${output}" \
    "GemDB 4.0.0.a10 or later required, found 4.0.0.a9"
}

test_check_version_rejects_3_7_5() {
  local output

  if output="$(gemdb::check_version "${FIXTURES}/3.7.5" 2>&1)"; then
    fail "3.7.5 should be rejected"
  fi
  assert_contains "${output}" \
    "GemDB 4.0.0.a10 or later required, found 3.7.5"
}

test_check_version_rejects_missing_version_file() {
  local output

  if output="$(gemdb::check_version "${FIXTURES}/no-version" 2>&1)"; then
    fail "A product without version.txt should be rejected"
  fi
  assert_contains "${output}" "version.txt"
}

test_run_build_fails_fast_without_product() {
  local output

  if output="$(unset GEMSTONE; run_build 2>&1)"; then
    fail "run_build should fail without a product"
  fi
  assert_contains "${output}" "No GemDB product"
  if [[ "${output}" == *"Creating GemDB stone"* ]]; then
    fail "No stone should be created without a product"
  fi
}

test_run_build_rejects_old_product() {
  local output

  if output="$(run_build --gemdb-PRODUCT="${FIXTURES}/4.0.0.a9" 2>&1)"; then
    fail "run_build should refuse 4.0.0.a9"
  fi
  assert_contains "${output}" \
    "GemDB 4.0.0.a10 or later required, found 4.0.0.a9"
  if [[ "${output}" == *"Creating GemDB stone"* ]]; then
    fail "No stone should be created for an old product"
  fi
}

test_run_sh_dispatches_GemDB64() {
  local output

  output="$(
    source "${BASE}/run.sh"
    SMALLTALK_CI_HOME="${FIXTURES}/dispatch"
    config_smalltalk="GemDB64-4.0.0.a10"
    config_colorful="false"
    config_debug="false"
    run
  )"
  assert_contains "${output}" "dispatched:gemdb"

  output="$(
    source "${BASE}/run.sh"
    SMALLTALK_CI_HOME="${FIXTURES}/dispatch"
    config_smalltalk="GemStone64-3.7.1"
    config_colorful="false"
    config_debug="false"
    run
  )"
  assert_contains "${output}" "dispatched:gemstone"
}

test_run_sh_accepts_gemdb_options() {
  (
    source "${BASE}/run.sh"
    parse_options --gemdb-PRODUCT=/opt/product -s GemDB64-4.0.0.a10 \
      > /dev/null 2>&1
  ) || fail "run.sh should reserve the --gemdb-* options"
}

source "${BASE}/lib/shunit2"
