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

Describe 'ConvertTo-RelText' {
    It 'turns <In> into <Out>' -ForEach @(
        @{ In = 'box\box2\save.dat'; Out = 'box/box2/save.dat' }
        @{ In = './box/a.txt'; Out = 'box/a.txt' }
        @{ In = '.\box\a.txt'; Out = 'box/a.txt' }
        @{ In = 'box/b.txt'; Out = 'box/b.txt' }
    ) {
        ConvertTo-RelText $In | Should -Be $Out
    }
}

Describe 'Get-OneLinerLines' -Tag 'oneliners' {
    It 'trims each item and normalizes its path' {
        $box = New-LabSandbox -LabDir $script:lab
        $lines = Get-OneLinerLines -LabDir $script:lab -Number 6 -Sandbox $box
        $lines -join '|' | Should -Be 'box/a.txt|c d.txt|box/b.txt'
    }

    It 'passes items down the pipeline one by one' {
        $box = New-LabSandbox -LabDir $script:lab
        (Get-OneLinerLines -LabDir $script:lab -Number 6 -Sandbox $box | Sort-Object) -join '|' |
            Should -Be 'box/a.txt|box/b.txt|c d.txt'
    }
}

Describe 'Invoke-ToolChild' {
    It 'runs the script in a child pwsh and splits stdout, stderr and the exit code' {
        $r = Invoke-ToolChild -ScriptPath (Join-Path $script:lab 'pwsh' 'Split.ps1') -Word hi
        $r.ExitCode | Should -Be 3
        $r.Stdout | Should -Be 'out hi'
        $r.Stderr | Should -Match 'err hi'
        $r.Stderr | Should -Not -Match 'out hi'
    }
}
