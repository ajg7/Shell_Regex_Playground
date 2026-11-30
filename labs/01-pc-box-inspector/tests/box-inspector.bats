load '../../../tools/bats/common'

TOOL=bash/box-inspector.sh

set_mtime() {
  touch -d "@$(date -d "$1" +%s)" "$2"
}

setup() {
  lab_sandbox >/dev/null
  find "$SANDBOX/box" -type f -exec touch -d "@$(date -d '2026-01-01 00:00' +%s)" {} +
  set_mtime '2026-03-01 09:13' "$SANDBOX/box/box3/b.log"
  set_mtime '2026-03-01 08:13' "$SANDBOX/box/box1/notes.txt"
  set_mtime '2026-03-01 07:13' "$SANDBOX/box/box2/Route 1/Old Rod.txt"
  set_mtime '2026-03-01 06:13' "$SANDBOX/box/box2/save.dat"
  set_mtime '2026-03-01 05:13' "$SANDBOX/box/box1/pikachu.png"
  set_mtime '2026-03-01 04:13' "$SANDBOX/box/box3/a.log"
}

strip_leading_space() {
  printf '%s\n' "$output" | sed 's/^[[:space:]]*//'
}

lines() {
  local IFS=$'\n'
  printf '%s\n' "$*"
}

assert_usage_on_stderr() {
  local mode
  for mode in ext biggest newest; do
    [[ "$stderr" == *"$mode"* ]] ||
      fail "expected the usage message on stderr to name '$mode', got: '$stderr'"
  done
  [ -z "$output" ] || fail "expected nothing on stdout (the usage goes to stderr), got: '$output'"
}

# bats test_tags=m1_1
@test "m1.1 counts by extension" {
  run_tool "$TOOL" ext "$SANDBOX"
  assert_success
  expected="$(lines '4 txt' '3 (none)' '2 log' '2 png' '1 dat' '1 gz')"
  assert_equal "$(strip_leading_space)" "$expected"
}

# bats test_tags=m1_1
@test "m1.1 uppercase extensions are lowercased" {
  mkdir -p "$BATS_TEST_TMPDIR/only-potion"
  cp "$SANDBOX/box/box2/potion.TXT" "$BATS_TEST_TMPDIR/only-potion/"
  run_tool "$TOOL" ext "$BATS_TEST_TMPDIR/only-potion"
  assert_success
  assert_equal "$(strip_leading_space)" "1 txt"
}

# bats test_tags=m1_2
@test "m1.2 biggest defaults to 5" {
  run_tool "$TOOL" biggest "$SANDBOX"
  assert_success
  expected="$(lines \
    $'2048\tbox/box2/save.dat' \
    $'1200\tbox/box1/pikachu.png' \
    $'900\tbox/box3/archive.tar.gz' \
    $'800\tbox/box1/eevee.png' \
    $'300\tbox/box2/Route 1/Old Rod.txt')"
  assert_equal "$output" "$expected"
}

# bats test_tags=m1_2
@test "m1.2 ties break by path" {
  run_tool "$TOOL" biggest "$SANDBOX/box/box3" 2
  assert_success
  expected="$(lines $'900\tarchive.tar.gz' $'70\ta.log')"
  assert_equal "$output" "$expected"
}

# bats test_tags=m1_3
@test "m1.3 newest 3" {
  run_tool "$TOOL" newest "$SANDBOX" 3
  assert_success
  expected="$(lines \
    $'2026-03-01 09:13\tbox/box3/b.log' \
    $'2026-03-01 08:13\tbox/box1/notes.txt' \
    $'2026-03-01 07:13\tbox/box2/Route 1/Old Rod.txt')"
  assert_equal "$output" "$expected"
}

# bats test_tags=m1_4
@test "m1.4 folder with spaces" {
  run_tool "$TOOL" ext "$SANDBOX/box/box2/Route 1"
  assert_success
  assert_equal "$(strip_leading_space)" "1 txt"
}

# bats test_tags=m1_4
@test "m1.4 missing folder" {
  run_tool_split "$TOOL" ext "$BATS_TEST_TMPDIR/no-such-box"
  assert_failure 1
  [[ "$stderr" == *"no such folder"* ]] ||
    fail "expected stderr to contain 'no such folder', got: '$stderr'"
  [ -z "$output" ] || fail "expected nothing on stdout for a missing folder, got: '$output'"
}

# bats test_tags=m1_4
@test "m1.4 empty folder" {
  mkdir -p "$BATS_TEST_TMPDIR/empty-box"
  run_tool_split "$TOOL" biggest "$BATS_TEST_TMPDIR/empty-box"
  assert_success
  [ -z "$output" ] || fail "expected no output for an empty folder, got: '$output'"
}


# bats test_tags=m1_4
@test "m1.4 bad mode" {
  run_tool_split "$TOOL" frobnicate "$SANDBOX"
  assert_failure 1
  assert_usage_on_stderr
}

# bats test_tags=m1_4
@test "m1.4 fewer than two arguments" {
  run_tool_split "$TOOL" ext
  assert_failure 1
  assert_usage_on_stderr
}
