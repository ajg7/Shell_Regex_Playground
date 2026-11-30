BeforeAll {
    . (Join-Path $PSScriptRoot '..' 'LabPath.ps1')
    $script:fixtures = Join-Path $PSScriptRoot 'fixtures'
}

Describe 'Resolve-Lab' {
    It 'resolves <_>' -ForEach '1', '01', 'labs/01', 'labs/01-demo', '01-demo' {
        $lab = Resolve-Lab -Name $_ -Root $script:fixtures
        $lab.Slug | Should -Be '01-demo'
        $lab.Number | Should -Be 1
        $lab.Dir | Should -Be (Join-Path $script:fixtures 'labs' '01-demo')
    }

    It 'lists available labs on no match' {
        { Resolve-Lab -Name '99' -Root $script:fixtures } | Should -Throw '*Available: 01-demo*'
    }
}
