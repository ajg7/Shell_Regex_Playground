$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$missing = 0

function Report([bool]$ok, [string]$thing, [string]$fix) {
    if ($ok) {
        Write-Host "OK $thing"
    } else {
        Write-Host "MISSING $thing → $fix"
        $script:missing++
    }
}

function Test-Wsl([string[]]$wslArgs) {
    $job = Start-Job { param($a) & wsl @a *> $null; $LASTEXITCODE } -ArgumentList (, $wslArgs)
    if (Wait-Job $job -Timeout 30) {
        $code = Receive-Job $job | Select-Object -Last 1
        Remove-Job $job -Force
        return ($code -eq 0)
    }
    Stop-Job $job
    Remove-Job $job -Force
    return $false
}

Report ($PSVersionTable.PSVersion.Major -ge 7) 'PowerShell 7+' 'install PowerShell 7 (winget install Microsoft.PowerShell)'

$pester = Get-Module -ListAvailable Pester | Where-Object { $_.Version -ge [version]'5.6' -and $_.Version -lt [version]'6.0' }
Report ([bool]$pester) 'Pester 5.x (>=5.6, <6)' 'Install-Module Pester -RequiredVersion 5.7.1 -Scope CurrentUser -Force -SkipPublisherCheck'

Report (Test-Wsl @('-d', 'Ubuntu', '-e', 'true')) 'WSL Ubuntu' 'restart WSL'

$bats = Join-Path $root 'tools/vendor/bats-core/bin/bats'
Report (Test-Path $bats) 'bats-core' './tools/Install-Deps.ps1'

Report (Test-Wsl @('-d', 'Ubuntu', '-e', 'which', 'shellcheck')) 'shellcheck' 'wsl sudo apt install -y shellcheck'

exit ([int]($missing -gt 0))
