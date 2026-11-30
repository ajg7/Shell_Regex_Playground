BeforeAll {
    $script:repo = Resolve-Path (Join-Path $PSScriptRoot '..' '..')
    $script:fixtures = Join-Path $PSScriptRoot 'fixtures'

    function Invoke-Runner {
        param([string[]]$Arguments, [hashtable]$Env = @{}, [string]$Preamble)
        $saved = @{}
        foreach ($k in $Env.Keys) {
            $saved[$k] = [Environment]::GetEnvironmentVariable($k)
            [Environment]::SetEnvironmentVariable($k, $Env[$k])
        }
        $runner = Join-Path $script:repo 'test.ps1'
        try {
            $out = if ($Preamble) {
                $quote = { param($s) "'" + ($s -replace "'", "''") + "'" }
                $argText = ($Arguments | ForEach-Object { if ($_ -like '-*') { $_ } else { & $quote $_ } }) -join ' '
                $cmd = "$Preamble; & $(& $quote $runner) -Root $(& $quote $script:fixtures) $argText; exit `$LASTEXITCODE"
                & pwsh -NoProfile -Command $cmd 2>&1 | Out-String
            } else {
                & pwsh -NoProfile -File $runner -Root $script:fixtures @Arguments 2>&1 | Out-String
            }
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

    It 'exits 1 and lists the milestones for a milestone with no tests' {
        $r = Invoke-Runner '-Lab', '01', '-Milestone', '1.9'
        $r.Code | Should -Be 1
        $r.Output | Should -Match ([regex]::Escape('No tests tagged 1.9 in lab 01. Milestones: 1.1, 1.2'))
        $r.Output | Should -Not -Match '== (bats|pester)'
    }

    It 'rejects a milestone that is not a number' {
        $r = Invoke-Runner '-Lab', '01', '-Milestone', 'one'
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'must look like 1\.1'
    }

    It 'accepts m1.1 as 1.1' {
        $r = Invoke-Runner '-Lab', '01', '-Milestone', 'm1.1'
        $r.Code | Should -Be 0
        $r.Output | Should -Match 'ok 1 demo passes'
        $r.Output | Should -Match 'Passed: 1, Failed: 0'
    }

    It 'fails when the selected tests run nothing' {
        $r = Invoke-Runner '-Lab', '01', '-OneLiners'
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'no bats tests ran'
        $r.Output | Should -Match 'no Pester tests ran'
    }

    It 'runs the Pester half when Pester 6 is loaded in the calling session' {
        if (-not (Get-Module -ListAvailable Pester | Where-Object { $_.Version -ge [version]'6.0' })) {
            Set-ItResult -Skipped -Because 'Pester 6 is not installed'
            return
        }
        $r = Invoke-Runner '-Lab', '01', '-Milestone', '1.1', '-Shell', 'pwsh' -Preamble 'Import-Module Pester -MinimumVersion 6.0 -ErrorAction Stop'
        $r.Code | Should -Be 0
        $r.Output | Should -Match 'Passed: 1, Failed: 0'
    }

    It 'reports an unreachable WSL distro and still runs the Pester half' {
        $r = Invoke-Runner @('-Lab', '01', '-Milestone', '1.1', '-Shell', 'both') @{ PLAYGROUND_WSL_DISTRO = 'NoSuchDistro' }
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'WSL'
        $r.Output | Should -Match 'wsl --list'
        $r.Output | Should -Match 'Passed: 1'
    }

    It 'reports an unreachable WSL distro for -Experiment and still runs the PowerShell half' {
        $r = Invoke-Runner @('-Lab', '01', '-Experiment') @{ PLAYGROUND_WSL_DISTRO = 'NoSuchDistro' }
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'wsl --list'
        $r.Output | Should -Match '== experiment: pwsh =='
    }

    It 'reports an unreachable WSL distro for -Lint' {
        $r = Invoke-Runner @('-Lab', '01', '-Lint', '-Shell', 'bash') @{ PLAYGROUND_WSL_DISTRO = 'NoSuchDistro' }
        $r.Code | Should -Be 1
        $r.Output | Should -Match 'wsl --list'
    }

    It 'names the shellcheck install fix when shellcheck is missing' {
        & wsl -d Ubuntu -e which shellcheck *> $null
        if ($LASTEXITCODE -eq 0) {
            Set-ItResult -Skipped -Because 'shellcheck is installed'
            return
        }
        $r = Invoke-Runner '-Lab', '01', '-Lint', '-Shell', 'bash'
        $r.Code | Should -Be 1
        $r.Output | Should -Match ([regex]::Escape('wsl sudo apt install -y shellcheck'))
        $r.Output | Should -Not -Match 'command not found'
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
