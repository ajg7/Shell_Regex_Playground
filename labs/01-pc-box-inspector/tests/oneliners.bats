load '../../../tools/bats/common'

setup() {
  lab_sandbox >/dev/null
}

normalized() {
  printf '%s\n' "$output" | sed 's|^\./||'
}

trimmed() {
  printf '%s\n' "$output" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'
}

# bats test_tags=oneliners
@test "oneliner 1" {
  run_oneliner 1
  assert_success
  assert_equal "$(trimmed)" "13"
}

# bats test_tags=oneliners
@test "oneliner 2" {
  run_oneliner 2
  assert_success
  assert_equal "$(normalized)" $'eevee.png\nnotes.txt\npikachu.png'
}

# bats test_tags=oneliners
@test "oneliner 3" {
  run_oneliner 3
  assert_success
  assert_equal "$(normalized)" "box/box2/save.dat"
}

# bats test_tags=oneliners
@test "oneliner 4" {
  run_oneliner 4
  assert_success
  assert_equal "$(trimmed)" "1070"
}

# bats test_tags=oneliners
@test "oneliner 5" {
  run_oneliner 5
  assert_success
  assert_equal "$(normalized | LC_ALL=C sort)" \
    "$(printf '%s\n' 'box/box2/Route 1/Old Rod.txt' 'box/box2/[shiny] charm.txt' | LC_ALL=C sort)"
}

# bats test_tags=oneliners
@test "oneliner 6" {
  run_oneliner 6
  assert_success
  assert_equal "$(normalized)" ".hidden"
}

# bats test_tags=oneliners
@test "oneliner 7" {
  run_oneliner 7
  assert_success
  assert_equal "$output" "$(cat "$SANDBOX/box/box3/README")"
}

# bats test_tags=oneliners
@test "oneliner 8" {
  run_oneliner 8
  assert_success
  assert_equal "$(trimmed)" "5"
}
