setup() {
  LAB_DIR="$BATS_TEST_DIRNAME/fixtures/labs/01-demo"
  load '../bats/common'
}

# bats test_tags=oneliners
@test "lab_sandbox copies data" {
  lab_sandbox
  assert_file_exist "$SANDBOX/notes.txt"
  assert_file_exist "$SANDBOX/sub/inner.txt"
}

@test "require_lf rejects CRLF" {
  run require_lf "$LAB_DIR/bash/crlf.sh"
  assert_failure
  assert_output --partial "save it as LF"
}

@test "require_lf accepts LF" {
  run require_lf "$LAB_DIR/bash/demo.sh"
  assert_success
}

@test "run_tool runs a lab script" {
  run_tool bash/demo.sh
  assert_success
  assert_output "demo"
}

@test "run_tool rejects a CRLF script" {
  run_tool bash/crlf.sh
  assert_failure
  assert_output --partial "save it as LF"
}

# bats test_tags=oneliners
@test "run_oneliner runs slot 2 in the sandbox" {
  lab_sandbox
  run_oneliner 2
  assert_success
  assert_output --partial "notes.txt"
}

# bats test_tags=oneliners
@test "empty slot names the task" {
  lab_sandbox
  run_oneliner 3
  assert_failure
  assert_output --partial "One-liner 3 is empty"
  run_oneliner 9
  assert_failure
  assert_output --partial "One-liner 9 is empty"
}

# bats test_tags=oneliners
@test "markers must be exact" {
  lab_sandbox
  run_oneliner 1
  assert_success
  assert_output --partial "two"
}

# bats test_tags=oneliners
@test "run_oneliner without a sandbox says to call lab_sandbox" {
  unset SANDBOX
  run_oneliner 2
  assert_failure
  assert_output --partial "call lab_sandbox first"
}

# bats test_tags=oneliners
@test "marker with trailing whitespace still starts a slot" {
  lab_sandbox
  run_oneliner 5
  assert_success
  assert_output "five"
}

@test "run_tool_split keeps stdout and stderr apart" {
  run_tool_split bash/split.sh
  assert_failure 3
  assert_output "out"
  [ "$stderr" = "err" ] || fail "expected stderr 'err', got: '$stderr'"
}

@test "run_tool_split rejects a CRLF script" {
  run run_tool_split bash/crlf.sh
  assert_failure
  assert_output --partial "save it as LF"
}

@test "normalized drops a leading ./ on every line" {
  output=$'./box/a.txt\nbox/b.txt\n./c d.txt'
  assert_equal "$(normalized)" $'box/a.txt\nbox/b.txt\nc d.txt'
}

@test "trimmed strips leading and trailing blanks" {
  output=$'      13  \n\t5'
  assert_equal "$(trimmed)" $'13\n5'
}
