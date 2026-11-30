BeforeAll {
    Import-Module "$PSScriptRoot/../../../tools/pester/Common.psm1" -Force
    $script:labDir = (Resolve-Path "$PSScriptRoot/..").Path

    function Get-OneLinerLines([int]$Number) {
        $out = Invoke-OneLiner -LabDir $script:labDir -Number $Number -Sandbox $script:sandbox
        @($out | ForEach-Object { (("$_".Trim()) -replace '\\', '/') -replace '^\./', '' })
    }
}

Describe 'One-liners' {
    BeforeEach {
        $script:sandbox = New-LabSandbox -LabDir $script:labDir
    }

    It 'oneliner 1' -Tag 'oneliners' {
        (Get-OneLinerLines 1) -join "`n" | Should -Be '13'
    }

    It 'oneliner 2' -Tag 'oneliners' {
        (Get-OneLinerLines 2) -join "`n" | Should -Be (('eevee.png', 'notes.txt', 'pikachu.png') -join "`n")
    }

    It 'oneliner 3' -Tag 'oneliners' {
        (Get-OneLinerLines 3) -join "`n" | Should -Be 'box/box2/save.dat'
    }

    It 'oneliner 4' -Tag 'oneliners' {
        (Get-OneLinerLines 4) -join "`n" | Should -Be '1070'
    }

    It 'oneliner 5' -Tag 'oneliners' {
        $actual = (Get-OneLinerLines 5 | Sort-Object) -join "`n"
        $expected = ('box/box2/Route 1/Old Rod.txt', 'box/box2/[shiny] charm.txt' | Sort-Object) -join "`n"
        $actual | Should -Be $expected
    }

    It 'oneliner 6' -Tag 'oneliners' {
        (Get-OneLinerLines 6) -join "`n" | Should -Be '.hidden'
    }

    It 'oneliner 7' -Tag 'oneliners' {
        $expected = (Get-Content -LiteralPath (Join-Path $script:sandbox 'box/box3/README') -Raw).TrimEnd()
        ((Get-OneLinerLines 7) -join "`n").TrimEnd() | Should -Be $expected
    }

    It 'oneliner 8' -Tag 'oneliners' {
        (Get-OneLinerLines 8) -join "`n" | Should -Be '5'
    }
}
