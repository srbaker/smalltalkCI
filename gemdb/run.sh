################################################################################
# This file provides GemDB support for smalltalkCI. GemDB is GemStone/S 64 4.0
# (4.0.0.a10 and later). Builds run on a Rowan stone created from the local
# product's extent0.rowan3.dbf with the product's own topaz; there is no
# product download and no GsDevKit_stones, superDoit or tODE. It is used in the
# context of a smalltalkCI build and it is not meant to be executed by itself.
################################################################################

readonly GEMDB_MINIMUM_VERSION="4.0.0.a10"

# Set by gemdb::parse_options from --gemdb-PRODUCT=<dir>.
GEMDB_PRODUCT=""

################################################################################
# Handle GemDB-specific options. Other options are ignored.
# Globals:
#   GEMDB_PRODUCT
# Arguments:
#   All positional parameters
################################################################################
gemdb::parse_options() {
  GEMDB_PRODUCT=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --gemdb-PRODUCT=*)
        GEMDB_PRODUCT="${1#*=}"
        ;;
      --gemdb-*)
        print_error_and_exit "Unknown GemDB-specific option: $1"
        ;;
    esac
    shift
  done
}

################################################################################
# Print the GemDB product directory: --gemdb-PRODUCT= wins over $GEMSTONE.
# Globals:
#   GEMDB_PRODUCT
#   GEMSTONE
################################################################################
gemdb::product_dir() {
  if is_not_empty "${GEMDB_PRODUCT}"; then
    echo "${GEMDB_PRODUCT}"
  elif is_not_empty "${GEMSTONE:-}"; then
    echo "${GEMSTONE}"
  else
    print_error_and_exit "No GemDB product: set \$GEMSTONE or pass \
--gemdb-PRODUCT=<dir> (GemDB ${GEMDB_MINIMUM_VERSION} or later)."
  fi
}

################################################################################
# Succeed if a GemStone version string is 4.0.0.a10 or later. Pre-releases of
# 4.0.0 are ordered alpha (a) < beta (b) < release candidate (rc) < release.
# Arguments:
#   Version string, e.g. 4.0.0.a10, 4.0.0 or 3.7.5
################################################################################
gemdb::is_supported_version() {
  local version="$1"
  local major minor patch tag number

  [[ "${version}" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)(\.?([a-z]+)([0-9]*))?$ ]] \
    || return 1
  major="${BASH_REMATCH[1]}"
  minor="${BASH_REMATCH[2]}"
  patch="${BASH_REMATCH[3]}"
  tag="${BASH_REMATCH[5]}"
  number="${BASH_REMATCH[6]:-0}"

  if (( 10#${major} != 4 )); then
    (( 10#${major} > 4 ))
  elif (( 10#${minor} != 0 || 10#${patch} != 0 )); then
    true # 4.x.y after 4.0.0
  else
    # 4.0.0: only alpha builds before a10 are too old.
    [[ "${tag}" != "a" ]] || (( 10#${number} >= 10 ))
  fi
}

################################################################################
# Fail unless the product's version.txt names GemDB 4.0.0.a10 or later.
# Arguments:
#   Product directory
################################################################################
gemdb::check_version() {
  local product_dir="$1"
  local version_file="${product_dir}/version.txt"
  local version

  if ! is_file "${version_file}"; then
    print_error_and_exit "No version.txt in GemDB product '${product_dir}'; \
GemDB ${GEMDB_MINIMUM_VERSION} or later required."
  fi
  # Line 1 is "GemStone/S 64 Bit", line 2 starts with the version.
  version="$(sed -n '2{s/^[[:space:]]*//;s/[[:space:]].*$//;p;}' "${version_file}")"
  if ! gemdb::is_supported_version "${version}"; then
    print_error_and_exit "GemDB ${GEMDB_MINIMUM_VERSION} or later required, \
found ${version:-an unknown version} in '${product_dir}'."
  fi
}

################################################################################
# Stone lifecycle.
#
# gemdb::create_stone records the PIDs of the services it starts, and
# gemdb::stop_stone only ever stops those PIDs, so a run never touches a stone
# or NetLDI it did not start. Each run uses its own GEMSTONE_GLOBAL_DIR, which
# keeps lock files and gslist listings apart from other runs and stones.
################################################################################

# PIDs of the stone and NetLDI started by gemdb::create_stone in this shell.
GEMDB_STONE_PID=""
GEMDB_LDI_PID=""

################################################################################
# Fail unless <name> is safe to use as a GemStone service name.
# Arguments:
#   Kind (for the message), name
################################################################################
gemdb::check_service_name() {
  if [[ ! "$2" =~ ^[A-Za-z][A-Za-z0-9_]{0,63}$ ]]; then
    print_error_and_exit "Invalid GemDB $1 name '$2' \
(expected [A-Za-z][A-Za-z0-9_]{0,63})."
  fi
}

################################################################################
# Print the PID of the running service <type> (Stone or Netldi) named <name>
# in this run's GEMSTONE_GLOBAL_DIR, or nothing if there is none.
# Globals:
#   GEMSTONE
#   GEMSTONE_GLOBAL_DIR
# Arguments:
#   Type, name
################################################################################
gemdb::service_pid() {
  { "${GEMSTONE}/bin/gslist" -clv 2>/dev/null || true; } \
    | awk -v type="$1" -v name="$2" \
        'NF >= 8 && $(NF-1) == type && $NF == name { print $4; exit }'
}

################################################################################
# Create a Rowan stone from the product's extent0.rowan3.dbf and start it and
# a NetLDI. <root> must not hold a previous stone's extent.
# Globals:
#   GEMSTONE (exported)
#   GEMSTONE_GLOBAL_DIR (exported)
#   GEMDB_STONE_PID
#   GEMDB_LDI_PID
# Arguments:
#   Product directory, root directory, stone name, NetLDI name
################################################################################
gemdb::create_stone() {
  local product_dir="$1"
  local root="$2"
  local stone="$3"
  local ldi="$4"
  local data="${root}/data"
  local log="${root}/log"
  local conf="${root}/conf"

  gemdb::check_service_name stone "${stone}"
  gemdb::check_service_name NetLDI "${ldi}"
  if is_file "${data}/extent0.dbf"; then
    print_error_and_exit "GemDB stone root '${root}' is already in use."
  fi

  mkdir -p "${data}" "${log}" "${root}/locks" "${conf}"
  export GEMSTONE="$(cd "${product_dir}" && pwd)"
  export GEMSTONE_GLOBAL_DIR="$(cd "${root}" && pwd)"

  if is_not_empty "$(gemdb::service_pid Stone "${stone}")"; then
    print_error_and_exit "A GemDB stone named '${stone}' is already running."
  fi
  if is_not_empty "$(gemdb::service_pid Netldi "${ldi}")"; then
    print_error_and_exit "A GemDB NetLDI named '${ldi}' is already running."
  fi

  "${GEMSTONE}/bin/copydbf" "${GEMSTONE}/bin/extent0.rowan3.dbf" \
    "${data}/extent0.dbf" > "${log}/copydbf.out" 2>&1 \
    || print_error_and_exit "Could not copy extent0.rowan3.dbf \
(see ${log}/copydbf.out)."
  chmod u+w "${data}/extent0.dbf"

  cat > "${conf}/${stone}.conf" <<EOC
DBF_EXTENT_NAMES = ${data}/extent0.dbf;
STN_TRAN_FULL_LOGGING = TRUE;
STN_TRAN_LOG_DIRECTORIES = ${data}/;
STN_TRAN_LOG_SIZES = 100 MB;
KEYFILE = ${GEMSTONE}/sys/community.starter.key;
SHR_PAGE_CACHE_SIZE_KB = 131072;
EOC
  : > "${conf}/system.conf"

  if ! "${GEMSTONE}/bin/startstone" -E "${conf}/${stone}.conf" \
      -z "${conf}/system.conf" -l "${log}/${stone}.log" "${stone}" \
      > "${log}/startstone.out" 2>&1; then
    GEMDB_STONE_PID="$(gemdb::service_pid Stone "${stone}")"
    cat "${log}/startstone.out" 1>&2
    print_error_and_exit "Could not start GemDB stone '${stone}' \
(see ${log}/${stone}.log)."
  fi
  GEMDB_STONE_PID="$(gemdb::service_pid Stone "${stone}")"
  "${GEMSTONE}/bin/waitstone" "${stone}" > "${log}/waitstone.out" 2>&1 \
    || print_error_and_exit "GemDB stone '${stone}' did not come up \
(see ${log}/${stone}.log)."

  # Linked topaz does not need a NetLDI; it is there for RPC logins.
  if ! "${GEMSTONE}/bin/startnetldi" -g -a "$(id -un)" \
      -l "${log}/${ldi}.log" "${ldi}" > "${log}/startnetldi.out" 2>&1; then
    GEMDB_LDI_PID="$(gemdb::service_pid Netldi "${ldi}")"
    cat "${log}/startnetldi.out" 1>&2
    print_error_and_exit "Could not start GemDB NetLDI '${ldi}' \
(see ${log}/${ldi}.log)."
  fi
  GEMDB_LDI_PID="$(gemdb::service_pid Netldi "${ldi}")"
}

################################################################################
# Run a topaz script as DataCurator in a linked session on <stone>. The first
# error stops topaz with a stack, and topaz's exit status is returned.
# Globals:
#   GEMSTONE
#   GEMSTONE_GLOBAL_DIR
# Arguments:
#   Stone name, topaz script file
################################################################################
gemdb::topaz() {
  local stone="$1"
  local script="$2"

  if ! is_file "${script}"; then
    print_error_and_exit "Topaz script '${script}' does not exist."
  fi
  {
    printf 'set gemstone %s user DataCurator pass swordfish\n' "${stone}"
    printf 'iferr 1 stk\n'
    printf 'iferr 2 exit 1\n'
    printf 'login\n'
    cat "${script}"
    printf '\nexit\n'
  } | "${GEMSTONE}/bin/topaz" -l -q
}

################################################################################
# Stop the service <type> named <name> if it is still the process <pid>.
# Arguments:
#   Type (Stone or Netldi), name, PID recorded when it was started
################################################################################
gemdb::stop_service() {
  local type="$1"
  local name="$2"
  local pid="$3"
  local attempt

  [[ "$(gemdb::service_pid "${type}" "${name}")" == "${pid}" ]] || return 0
  if [[ "${type}" == "Netldi" ]]; then
    "${GEMSTONE}/bin/stopnetldi" "${name}" > /dev/null 2>&1 || true
  else
    "${GEMSTONE}/bin/stopstone" "${name}" DataCurator swordfish \
      > /dev/null 2>&1 || true
  fi
  for attempt in $(seq 30); do
    [[ "$(gemdb::service_pid "${type}" "${name}")" == "${pid}" ]] || return 0
    sleep 1
  done
  print_error "Could not stop GemDB ${type} '${name}' (pid ${pid})."
  return 1
}

################################################################################
# Stop the NetLDI and stone that gemdb::create_stone started in this shell.
# Anything else, including services with the same names, is left alone.
# Globals:
#   GEMDB_STONE_PID
#   GEMDB_LDI_PID
# Arguments:
#   Stone name, NetLDI name
################################################################################
gemdb::stop_stone() {
  local stone="$1"
  local ldi="$2"
  local status=0

  if is_not_empty "${GEMDB_LDI_PID}"; then
    gemdb::stop_service Netldi "${ldi}" "${GEMDB_LDI_PID}" || status=1
    GEMDB_LDI_PID=""
  fi
  if is_not_empty "${GEMDB_STONE_PID}"; then
    gemdb::stop_service Stone "${stone}" "${GEMDB_STONE_PID}" || status=1
    GEMDB_STONE_PID=""
  fi
  return "${status}"
}

################################################################################
# EXIT handler: stop the stone and keep the exit status, failing a passing run
# if the stone could not be stopped.
# Arguments:
#   Stone name, NetLDI name
################################################################################
gemdb::on_exit() {
  local status=$?

  if ! gemdb::stop_stone "$1" "$2" && [[ "${status}" -eq 0 ]]; then
    status=1
  fi
  return "${status}"
}

################################################################################
# Stop <stone> and <ldi> when the shell exits, however it exits. smalltalkCI's
# own EXIT handler, if present, still runs afterwards.
# Arguments:
#   Stone name, NetLDI name
################################################################################
gemdb::stop_on_exit() {
  local next=""

  gemdb::check_service_name stone "$1"
  gemdb::check_service_name NetLDI "$2"
  if declare -F handle_exit > /dev/null; then
    next="; handle_exit"
  fi
  trap "gemdb::on_exit '$1' '$2'${next}" EXIT
  trap 'exit 129' HUP
  trap 'exit 143' TERM
}

################################################################################
# Print <string> as a Smalltalk string literal body: single quotes doubled.
# Arguments:
#   String
################################################################################
gemdb::smalltalk_quote() {
  printf '%s' "${1//\'/\'\'}"
}

################################################################################
# Print gemdb/load-smalltalkci.tpz with its placeholders filled in: load
# smalltalkCI through the Rowan load spec at <spec_url>, from the checkout in
# <projects_home>.
# Globals:
#   SMALLTALK_CI_HOME
# Arguments:
#   Spec URL, projects home
################################################################################
gemdb::load_smalltalkci_script() {
  local spec_url projects_home fragment

  spec_url="$(gemdb::smalltalk_quote "$1")"
  projects_home="$(gemdb::smalltalk_quote "$2")"
  fragment="$(< "${SMALLTALK_CI_HOME}/gemdb/load-smalltalkci.tpz")"
  fragment="${fragment//@SPEC_URL@/"${spec_url}"}"
  fragment="${fragment//@PROJECTS_HOME@/"${projects_home}"}"
  printf '%s\n' "${fragment}"
}

################################################################################
# Write the topaz script that loads smalltalkCI through its Rowan spec
# (gemdb/load-smalltalkci.tpz) and then loads and tests the project that
# <ston> describes, writing the JUnit XML to <xml_dir>.
# Globals:
#   SMALLTALK_CI_HOME
# Arguments:
#   Script file, smalltalkCI spec (.ston) file, XML directory
################################################################################
gemdb::write_session_script() {
  local script="$1"
  local ston="$2"
  local xml_dir="$3"
  local home

  home="$(cd "${SMALLTALK_CI_HOME}" && pwd)"
  {
    gemdb::load_smalltalkci_script "file:${home}/rowan/specs/SmalltalkCI.ston" \
      "$(dirname "${home}")"
    printf 'run\n'
    printf "SmalltalkCIGemDB loadAndTest: '%s' xmlLogDirPath: '%s'.\n" \
      "$(gemdb::smalltalk_quote "${ston}")" \
      "$(gemdb::smalltalk_quote "${xml_dir}")"
    printf '%%\n'
  } > "${script}"
}

################################################################################
# Load smalltalkCI into the running stone, then load and test the project, in
# one topaz session. SmalltalkCIGemDB reads and deletes the build status after
# each stage and signals an error on red, which makes topaz exit non-zero; so a
# zero exit means the project loaded and its tests passed, and only then is
# [success] reported.
# Globals:
#   SMALLTALK_CI_BUILD
#   BUILD_STATUS_FILE
# Arguments:
#   Stone name, root directory, smalltalkCI spec (.ston) file
################################################################################
gemdb::run_session() {
  local stone="$1"
  local root="$2"
  local ston="$3"
  local script="${root}/session.tpz"
  local status=0

  gemdb::write_session_script "${script}" "${ston}" "${SMALLTALK_CI_BUILD}"
  rm -f "${BUILD_STATUS_FILE}"
  fold_start run_session "Loading and testing project on GemDB..."
    gemdb::topaz "${stone}" "${script}" || status=$?
  fold_end run_session

  if is_nonzero "${status}"; then
    print_error_and_exit "GemDB build failed: the project did not load or \
its tests did not pass (see above)."
  fi
  echo "[success]" > "${BUILD_STATUS_FILE}"
}

################################################################################
# Main entry point for GemDB builds.
# Locals:
#   config_ston
# Globals:
#   SMALLTALK_CI_BUILD
# Arguments:
#   All positional parameters
################################################################################
run_build() {
  local product_dir
  local stone="smalltalkci_$$"
  local ldi="smalltalkci_ldi_$$"
  local root

  gemdb::parse_options "$@"
  case "$(uname -s)" in
    "Linux"|"Darwin")
      ;;
    *)
      print_error_and_exit "GemDB is not supported on '$(uname -s)'"
      ;;
  esac
  product_dir="$(gemdb::product_dir)" || exit 1
  gemdb::check_version "${product_dir}"
  root="${SMALLTALK_CI_BUILD}/gemdb_${stone}"

  gemdb::stop_on_exit "${stone}" "${ldi}"
  fold_start create_stone "Creating GemDB stone..."
    print_info "Creating GemDB stone ${stone} in ${root}..."
    gemdb::create_stone "${product_dir}" "${root}" "${stone}" "${ldi}"
  fold_end create_stone

  gemdb::run_session "${stone}" "${root}" "${config_ston}"
}
