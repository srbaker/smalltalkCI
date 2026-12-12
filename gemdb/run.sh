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
