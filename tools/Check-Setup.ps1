$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'Wsl.ps1')
$missing = 0
$distro = Get-WslDistro

function Report([bool]$ok, [string]$thing, [string]$fix) {
    if ($ok) {
        Write-Host "OK $thing"
    } else {
        Write-Host "MISSING $thing → $fix"
        $script:missing++
    }
}

Report ($PSVersionTable.PSVersion.Major -ge 7) 'PowerShell 7+' 'install PowerShell 7 (winget install Microsoft.PowerShell)'

$pester = Get-Module -ListAvailable Pester | Where-Object { $_.Version -ge [version]'5.6' -and $_.Version -lt [version]'6.0' }
Report ([bool]$pester) 'Pester 5.x (>=5.6, <6)' 'Install-Module Pester -RequiredVersion 5.7.1 -Scope CurrentUser -Force -SkipPublisherCheck'

$wslOk = Test-Wsl -Arguments @('-d', $distro, '-e', 'true')
Report $wslOk "WSL $distro" "run 'wsl --list' and set PLAYGROUND_WSL_DISTRO, or restart WSL"

$bats = Join-Path $root 'tools/vendor/bats-core/bin/bats'
Report (Test-Path $bats) 'bats-core' './tools/Install-Deps.ps1'

Report ($wslOk -and (Test-Wsl -Arguments @('-d', $distro, '-e', 'which', 'shellcheck'))) 'shellcheck' 'wsl sudo apt install -y shellcheck'

exit ([int]($missing -gt 0))
