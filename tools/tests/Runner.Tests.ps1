BeforeAll {
    $script:repo = Resolve-Path (Join-Path $PSScriptRoot '..' '..')
    $script:fixtures = Join-Path $PSScriptRoot 'fixtures'

    function Invoke-Runner {
        param([string[]]$Arguments, [hashtable]$Env = @{})
        $saved = @{}
        foreach ($k in $Env.Keys) {
            $saved[$k] = [Environment]::GetEnvironmentVariable($k)
            [Environment]::SetEnvironmentVariable($k, $Env[$k])
        }
        try {
            $out = & pwsh -NoProfile -File (Join-Path $script:repo 'test.ps1') -Root $script:fixtures @Arguments 2>&1 | Out-String
            [pscustomobject]@{ Code = $LASTEXITCODE; Output = $out }
        } finally {
            foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $saved[$k]) }
        }
    }
}

Describe 'test.ps1' {
    It 'exits 0 when the milestone passes in both shells' {
        $r = Invoke-Runner '-Lab', '01', '-Milestone', '1.1'
        $r.Code | Should -Be 0
    }

    It 'exits 1 when the milestone has a failing test' {
        $r = Invoke-Runner '-Lab', '01', '-Milestone', '1.2'
        $r.Code | Should -Be 1
    }

    It 'runs no bats for -Shell pwsh' {
        $r = Invoke-Runner '-Lab', '01', '-Milestone', '1.1', '-Shell', 'pwsh'
        $r.Code | Should -Be 0
        $r.Output | Should -Not -Match 'bats'
    }

    It 'exits 1 and lists labs for an unknown lab' {
        $r = Invoke-Runner '-Lab', '99'
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'Available:'
    }

    It 'reports an unreachable WSL distro and still runs the Pester half' {
        $r = Invoke-Runner @('-Lab', '01', '-Milestone', '1.1', '-Shell', 'both') @{ PLAYGROUND_WSL_DISTRO = 'NoSuchDistro' }
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'WSL'
        $r.Output | Should -Match 'wsl --list'
        $r.Output | Should -Match 'Passed: 1'
    }

    It 'fails with the install fix when Pester 5 cannot be imported' {
        $r = Invoke-Runner @('-Lab', '01', '-Milestone', '1.1', '-Shell', 'pwsh') @{ PLAYGROUND_PESTER_MIN = '99.0' }
        $r.Code | Should -Be 1
        $r.Output | Should -Match ([regex]::Escape('Install-Module Pester -RequiredVersion 5.7.1'))
    }

    It 'points to Install-Deps when bats is missing' {
        $r = Invoke-Runner @('-Lab', '01', '-Milestone', '1.1', '-Shell', 'both') @{ PLAYGROUND_BATS = 'missing/bats' }
        $r.Code | Should -Be 1
        $r.Output | Should -Match ([regex]::Escape('./tools/Install-Deps.ps1'))
        $r.Output | Should -Match 'Passed: 1'
    }
}
