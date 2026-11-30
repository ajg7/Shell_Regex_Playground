Describe 'demo' {
    It 'passes' -Tag 'm1.1' {
        1 | Should -Be 1
    }
    It 'fails' -Tag 'm1.2' {
        1 | Should -Be 2
    }
}
