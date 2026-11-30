# bats test_tags=m1_1
@test "demo passes" {
  [ 1 -eq 1 ]
}

# bats test_tags=m1_2
@test "demo fails" {
  [ 1 -eq 2 ]
}
