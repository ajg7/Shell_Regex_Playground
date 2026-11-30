_PLAYGROUND_VENDOR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../vendor" && pwd)"
load "$_PLAYGROUND_VENDOR/bats-support/load"
load "$_PLAYGROUND_VENDOR/bats-assert/load"
load "$_PLAYGROUND_VENDOR/bats-file/load"
bats_require_minimum_version 1.5.0

: "${LAB_DIR:=$(cd "$BATS_TEST_DIRNAME/.." && pwd)}"
export LAB_DIR

lab_sandbox() {
  SANDBOX="$BATS_TEST_TMPDIR/box-sandbox"
  mkdir -p "$SANDBOX"
  if [ -d "$LAB_DIR/data" ]; then
    cp -R "$LAB_DIR/data/." "$SANDBOX/"
  fi
  export SANDBOX
  echo "$SANDBOX"
}

require_lf() {
  if grep -q $'\r' "$1"; then
    echo "$1 has Windows line endings (CRLF), save it as LF"
    return 1
  fi
}

_run_fail() {
  run bash -c 'printf "%s\n" "$1"; exit 1' _ "$1"
}

run_tool() {
  local script="$1" msg
  shift
  msg="$(require_lf "$LAB_DIR/$script")" || { _run_fail "$msg"; return 0; }
  run bash "$LAB_DIR/$script" "$@"
}

run_tool_split() {
  local script="$1" msg
  shift
  msg="$(require_lf "$LAB_DIR/$script")" || { fail "$msg"; return 1; }
  run --separate-stderr bash "$LAB_DIR/$script" "$@"
}

normalized() {
  printf '%s\n' "$output" | sed 's|^\./||'
}

trimmed() {
  printf '%s\n' "$output" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'
}

_oneliner_slot() {
  awk -v n="$2" '
    /^# [0-9]+[[:blank:]]*$/ { if (on) exit; on = ($2 == n); next }
    on && NF { print }
  ' "$1"
}

run_oneliner() {
  local n="$1" file="$LAB_DIR/attempts/oneliners.sh" cmd="" msg
  if [ -z "${SANDBOX:-}" ]; then
    _run_fail "SANDBOX is not set, call lab_sandbox first"
    return 0
  fi
  if [ -f "$file" ]; then
    msg="$(require_lf "$file")" || { _run_fail "$msg"; return 0; }
    cmd="$(_oneliner_slot "$file" "$n")"
  fi
  if [ -z "${cmd//[[:space:]]/}" ]; then
    _run_fail "One-liner $n is empty. Do task $n in oneliners.md at the prompt, then paste your command under '# $n'."
    return 0
  fi
  cd "$SANDBOX" || return 1
  run bash -c "$cmd"
}
