BeforeAll {
    Import-Module "$PSScriptRoot/../../../tools/pester/Common.psm1" -Force
    $script:labDir = (Resolve-Path "$PSScriptRoot/..").Path
}

Describe 'One-liners' {
    BeforeEach {
        $script:sandbox = New-LabSandbox -LabDir $script:labDir
        $script:slot = @{ LabDir = $script:labDir; Sandbox = $script:sandbox }
    }

    It 'oneliner 1' -Tag 'oneliners' {
        (Get-OneLinerLines @slot -Number 1) -join "`n" | Should -Be '13'
    }

    It 'oneliner 2' -Tag 'oneliners' {
        (Get-OneLinerLines @slot -Number 2) -join "`n" | Should -Be (('eevee.png', 'notes.txt', 'pikachu.png') -join "`n")
    }

    It 'oneliner 3' -Tag 'oneliners' {
        (Get-OneLinerLines @slot -Number 3) -join "`n" | Should -Be 'box/box2/save.dat'
    }

    It 'oneliner 4' -Tag 'oneliners' {
        (Get-OneLinerLines @slot -Number 4) -join "`n" | Should -Be '1070'
    }

    It 'oneliner 5' -Tag 'oneliners' {
        $actual = (Get-OneLinerLines @slot -Number 5 | Sort-Object) -join "`n"
        $expected = ('box/box2/Route 1/Old Rod.txt', 'box/box2/[shiny] charm.txt' | Sort-Object) -join "`n"
        $actual | Should -Be $expected
    }

    It 'oneliner 6' -Tag 'oneliners' {
        (Get-OneLinerLines @slot -Number 6) -join "`n" | Should -Be '.hidden'
    }

    It 'oneliner 7' -Tag 'oneliners' {
        $expected = (Get-Content -LiteralPath (Join-Path $script:sandbox 'box/box3/README') -Raw).TrimEnd()
        ((Get-OneLinerLines @slot -Number 7) -join "`n").TrimEnd() | Should -Be $expected
    }

    It 'oneliner 8' -Tag 'oneliners' {
        (Get-OneLinerLines @slot -Number 8) -join "`n" | Should -Be '5'
    }
}
