[CmdletBinding()]
param(
    [string]$Lab,
    [string]$Milestone,
    [ValidateSet('bash', 'pwsh', 'both')][string]$Shell = 'both',
    [switch]$OneLiners,
    [switch]$Experiment,
    [switch]$Lint,
    [switch]$Tooling,
    [string]$Root = $PSScriptRoot
)

$ErrorActionPreference = 'Continue'
$repo = $PSScriptRoot
. (Join-Path $repo 'tools/LabPath.ps1')

$distro = if ($env:PLAYGROUND_WSL_DISTRO) { $env:PLAYGROUND_WSL_DISTRO } else { 'Ubuntu' }
$batsRel = if ($env:PLAYGROUND_BATS) { $env:PLAYGROUND_BATS } else { 'tools/vendor/bats-core/bin/bats' }
$script:failed = $false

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

function Get-RelPath([string]$path) {
    [IO.Path]::GetRelativePath($repo, $path) -replace '\\', '/'
}

function Test-WslReady {
    if (-not $script:wslChecked) {
        $script:wslChecked = $true
        $batsPath = if ([IO.Path]::IsPathRooted($batsRel)) { $batsRel } else { Join-Path $repo $batsRel }
        if (-not (Test-Path $batsPath)) {
            Write-Host "FAIL bats not found at '$batsRel' → fix: ./tools/Install-Deps.ps1"
            $script:wslReady = $false
        } elseif (-not (Test-Wsl @('-d', $distro, '-e', 'true'))) {
            Write-Host "FAIL WSL distro '$distro' is not reachable → fix: run 'wsl --list' and set PLAYGROUND_WSL_DISTRO, or restart WSL"
            $script:wslReady = $false
        } else {
            $script:wslReady = $true
        }
    }
    $script:wslReady
}

function Invoke-Bats([string[]]$paths, [string]$filter) {
    if (-not (Test-WslReady)) { $script:failed = $true; return }
    $batsArgs = @()
    if ($filter) { $batsArgs += '--filter-tags', $filter }
    Write-Host "== bats: $($paths -join ' ') =="
    & wsl -d $distro --cd $repo -- $batsRel @batsArgs @paths
    if ($LASTEXITCODE -ne 0) { $script:failed = $true }
}

function Invoke-PesterSuite([string[]]$paths, [string[]]$tag, [string[]]$excludeTag) {
    $minPester = if ($env:PLAYGROUND_PESTER_MIN) { $env:PLAYGROUND_PESTER_MIN } else { '5.6' }
    try {
        Import-Module Pester -MinimumVersion $minPester -MaximumVersion 5.99 -ErrorAction Stop
        $cfg = New-PesterConfiguration
        $cfg.Run.Path = $paths
        $cfg.Run.PassThru = $true
        $cfg.Output.Verbosity = 'Detailed'
        if ($tag) { $cfg.Filter.Tag = $tag }
        if ($excludeTag) { $cfg.Filter.ExcludeTag = $excludeTag }
        Write-Host "== pester: $($paths -join ' ') =="
        $result = Invoke-Pester -Configuration $cfg -ErrorAction Stop
    } catch {
        Write-Host "FAIL Pester 5.x could not run: $($_.Exception.Message) → fix: Install-Module Pester -RequiredVersion 5.7.1 -Scope CurrentUser -Force -SkipPublisherCheck"
        $script:failed = $true
        return
    }
    if (-not $result -or $result.FailedCount -gt 0 -or $result.FailedBlocksCount -gt 0 -or $result.FailedContainersCount -gt 0) {
        $script:failed = $true
    }
}

if ($Tooling) {
    $toolTests = Join-Path $repo 'tools/tests'
    $pesterFiles = @(Get-ChildItem $toolTests -Filter '*.Tests.ps1' -File | ForEach-Object FullName)
    if ($pesterFiles) { Invoke-PesterSuite $pesterFiles }
    $batsFiles = @(Get-ChildItem $toolTests -Filter '*.bats' -File | ForEach-Object { Get-RelPath $_.FullName })
    if ($batsFiles) { Invoke-Bats $batsFiles $null }
    exit ([int]$script:failed)
}

if (-not $Lab) {
    Write-Host 'FAIL -Lab is required (or use -Tooling)'
    exit 1
}

try {
    $labInfo = Resolve-Lab -Name $Lab -Root $Root
} catch {
    Write-Host $_.Exception.Message
    exit 1
}

$testsDir = Join-Path $labInfo.Dir 'tests'
$runBash = $Shell -in 'bash', 'both'
$runPwsh = $Shell -in 'pwsh', 'both'

if ($Experiment) {
    if ($runBash) {
        Write-Host '== experiment: bash =='
        & wsl -d $distro --cd $repo -- bash (Get-RelPath (Join-Path $labInfo.Dir 'experiment/run.sh'))
    }
    if ($runPwsh) {
        Write-Host '== experiment: pwsh =='
        $script = Join-Path $labInfo.Dir 'experiment/Run.ps1'
        if (Test-Path $script) { & $script } else { Write-Host "no $script" }
    }
    exit 0
}

if ($Lint) {
    if ($runBash) {
        $sh = @(Get-ChildItem (Join-Path $labInfo.Dir 'bash') -Filter '*.sh' -File -ErrorAction SilentlyContinue | ForEach-Object { Get-RelPath $_.FullName })
        if ($sh) {
            Write-Host '== lint: shellcheck =='
            & wsl -d $distro --cd $repo -- shellcheck @sh
            if ($LASTEXITCODE -ne 0) { $script:failed = $true }
        }
    }
    if ($runPwsh) {
        if (Get-Module -ListAvailable PSScriptAnalyzer) {
            Write-Host '== lint: PSScriptAnalyzer =='
            $issues = @(Get-ChildItem (Join-Path $labInfo.Dir 'pwsh') -Filter '*.ps1' -File -ErrorAction SilentlyContinue |
                ForEach-Object { Invoke-ScriptAnalyzer -Path $_.FullName })
            $issues | Format-Table -AutoSize | Out-String | Write-Host
            if ($issues) { $script:failed = $true }
        } else {
            Write-Host 'PSScriptAnalyzer not installed; skipping pwsh lint'
        }
    }
    exit ([int]$script:failed)
}

if ($OneLiners) {
    $batsFilter = 'oneliners'; $tag = @('oneliners'); $exclude = $null
} elseif ($Milestone) {
    $batsFilter = "m$($Milestone.Replace('.', '_')),!oneliners"; $tag = @("m$Milestone"); $exclude = @('oneliners')
} else {
    $batsFilter = '!oneliners'; $tag = $null; $exclude = @('oneliners')
}

if ($runBash) {
    if (Test-Path $testsDir) {
        $batsFiles = @(Get-ChildItem $testsDir -Filter '*.bats' -File | ForEach-Object { Get-RelPath $_.FullName })
        if ($batsFiles) { Invoke-Bats $batsFiles $batsFilter }
    }
}
if ($runPwsh) {
    if (Test-Path $testsDir) {
        if (Get-ChildItem $testsDir -Filter '*.Tests.ps1' -File) { Invoke-PesterSuite @($testsDir) $tag $exclude }
    }
}

exit ([int]$script:failed)
