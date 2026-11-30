BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '..' 'pester' 'Common.psm1') -Force
    $script:lab = Join-Path $PSScriptRoot 'fixtures' 'labs' '01-demo'
}

Describe 'New-LabSandbox' {
    It 'copies data into the sandbox' {
        $box = New-LabSandbox -LabDir $script:lab
        $box | Should -BeLike "$TestDrive*"
        Join-Path $box 'notes.txt' | Should -Exist
        Join-Path $box 'sub' 'inner.txt' | Should -Exist
    }
}

Describe 'Get-OneLiner' -Tag 'oneliners' {
    It 'returns slot 2 as a scriptblock' {
        $sb = Get-OneLiner -LabDir $script:lab -Number 2
        $sb | Should -BeOfType [scriptblock]
        $sb.ToString().Trim() | Should -Be 'Get-ChildItem -Name'
    }

    It 'names the task for empty slot <_>' -ForEach 3, 9 {
        { Get-OneLiner -LabDir $script:lab -Number $_ } |
            Should -Throw "One-liner $_ is empty. Do task $_ in oneliners.md at the prompt, then paste your command under '# $_'."
    }

    It 'only treats exact markers as slots' {
        $sb = Get-OneLiner -LabDir $script:lab -Number 1
        $sb.ToString() | Should -BeLike '*"two"*'
    }
}

Describe 'Invoke-OneLiner' -Tag 'oneliners' {
    It 'runs slot 2 in the sandbox' {
        $box = New-LabSandbox -LabDir $script:lab
        $out = Invoke-OneLiner -LabDir $script:lab -Number 2 -Sandbox $box
        $out | Should -Contain 'notes.txt'
    }

    It 'restores the location afterwards' {
        $before = (Get-Location).Path
        $box = New-LabSandbox -LabDir $script:lab
        Invoke-OneLiner -LabDir $script:lab -Number 2 -Sandbox $box | Out-Null
        (Get-Location).Path | Should -Be $before
    }

    It 'restores the location when the slot is empty' {
        $before = (Get-Location).Path
        $box = New-LabSandbox -LabDir $script:lab
        { Invoke-OneLiner -LabDir $script:lab -Number 3 -Sandbox $box } | Should -Throw '*One-liner 3 is empty*'
        (Get-Location).Path | Should -Be $before
    }
}

Describe 'Get-OneLiner trailing whitespace' -Tag 'oneliners' {
    It 'finds a marker with a trailing space' {
        (Get-OneLiner -LabDir $script:lab -Number 5).ToString().Trim() | Should -Be '"five"'
    }
}
