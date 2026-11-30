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
. (Join-Path $repo 'tools/Wsl.ps1')

$distro = Get-WslDistro
$batsRel = if ($env:PLAYGROUND_BATS) { $env:PLAYGROUND_BATS } else { 'tools/vendor/bats-core/bin/bats' }
$script:failed = $false

function Get-RelPath([string]$path) {
    [IO.Path]::GetRelativePath($repo, $path) -replace '\\', '/'
}

function Test-WslReachable {
    if ($null -eq $script:wslReachable) {
        $script:wslReachable = Test-Wsl -Arguments @('-d', $distro, '-e', 'true')
        if (-not $script:wslReachable) {
            Write-Host "FAIL WSL distro '$distro' is not reachable → fix: run 'wsl --list' and set PLAYGROUND_WSL_DISTRO, or restart WSL"
        }
    }
    $script:wslReachable
}

function Test-WslReady {
    if ($null -eq $script:wslReady) {
        $batsPath = if ([IO.Path]::IsPathRooted($batsRel)) { $batsRel } else { Join-Path $repo $batsRel }
        if (-not (Test-Path $batsPath)) {
            Write-Host "FAIL bats not found at '$batsRel' → fix: ./tools/Install-Deps.ps1"
            $script:wslReady = $false
        } else {
            $script:wslReady = Test-WslReachable
        }
    }
    $script:wslReady
}

function Invoke-Bats([string[]]$paths, [string]$filter) {
    if (-not (Test-WslReady)) { $script:failed = $true; return }
    $batsArgs = @()
    if ($filter) { $batsArgs += '--filter-tags', $filter }
    $count = & wsl -d $distro --cd $repo -e $batsRel --count @batsArgs @paths 2>$null
    if ($LASTEXITCODE -eq 0 -and "$count".Trim() -eq '0') {
        $what = if ($filter) { " matching tags '$filter'" } else { '' }
        Write-Host "FAIL no bats tests ran$what in $($paths -join ' ')"
        $script:failed = $true
        return
    }
    Write-Host "== bats: $($paths -join ' ') =="
    & wsl -d $distro --cd $repo -- $batsRel @batsArgs @paths
    if ($LASTEXITCODE -ne 0) { $script:failed = $true }
}

function Invoke-PesterSuite([string[]]$paths, [string[]]$tag, [string[]]$excludeTag) {
    $minPester = if ($env:PLAYGROUND_PESTER_MIN) { $env:PLAYGROUND_PESTER_MIN } else { '5.6' }
    $childArgs = @('-NoProfile', '-File', (Join-Path $repo 'tools/pester/Run-Pester.ps1'),
        '-Paths', ($paths -join '|'), '-MinimumVersion', $minPester)
    if ($tag) { $childArgs += '-Tag', ($tag -join '|') }
    if ($excludeTag) { $childArgs += '-ExcludeTag', ($excludeTag -join '|') }
    & ([Environment]::ProcessPath) @childArgs
    if ($LASTEXITCODE -ne 0) { $script:failed = $true }
}

function Get-LabMilestone([string]$dir, [bool]$bash, [bool]$pwsh) {
    $found = @()
    if ($bash) {
        $found += Get-ChildItem $dir -Filter '*.bats' -File |
            Select-String -Pattern '^\s*#\s*bats\s+(?:file_)?test_tags=(.*)$' |
            ForEach-Object { [regex]::Matches($_.Matches[0].Groups[1].Value, '(?<!\w)m(\d+)_(\d+)(?!\w)') } |
            ForEach-Object { "$($_.Groups[1].Value).$($_.Groups[2].Value)" }
    }
    if ($pwsh) {
        $found += Get-ChildItem $dir -Filter '*.Tests.ps1' -File |
            Select-String -Pattern '-Tag\b' |
            ForEach-Object { [regex]::Matches($_.Line, '[''"]m(\d+)\.(\d+)[''"]') } |
            ForEach-Object { "$($_.Groups[1].Value).$($_.Groups[2].Value)" }
    }
    @($found | Sort-Object -Unique { [version]$_ })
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
        if (Test-WslReachable) {
            Write-Host '== experiment: bash =='
            & wsl -d $distro --cd $repo -- bash (Get-RelPath (Join-Path $labInfo.Dir 'experiment/run.sh'))
        } else {
            $script:failed = $true
        }
    }
    if ($runPwsh) {
        Write-Host '== experiment: pwsh =='
        $script = Join-Path $labInfo.Dir 'experiment/Run.ps1'
        if (Test-Path $script) { & $script } else { Write-Host "no $script" }
    }
    exit ([int]$script:failed)
}

if ($Lint) {
    if ($runBash) {
        $sh = @(Get-ChildItem (Join-Path $labInfo.Dir 'bash') -Filter '*.sh' -File -ErrorAction SilentlyContinue | ForEach-Object { Get-RelPath $_.FullName })
        if ($sh) {
            if (-not (Test-WslReachable)) {
                $script:failed = $true
            } elseif (-not (Test-Wsl -Arguments @('-d', $distro, '-e', 'which', 'shellcheck'))) {
                Write-Host 'FAIL shellcheck not installed → fix: wsl sudo apt install -y shellcheck'
                $script:failed = $true
            } else {
                Write-Host '== lint: shellcheck =='
                & wsl -d $distro --cd $repo -- shellcheck @sh
                if ($LASTEXITCODE -ne 0) { $script:failed = $true }
            }
        }
    }
    if ($runPwsh) {
        if (Get-Module -ListAvailable PSScriptAnalyzer) {
            Write-Host '== lint: PSScriptAnalyzer =='
            $issues = @(Get-ChildItem (Join-Path $labInfo.Dir 'pwsh') -Filter '*.ps1' -File -ErrorAction SilentlyContinue |
                ForEach-Object { Invoke-ScriptAnalyzer -Path $_.FullName -Severity Warning, Error })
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
    $m = $Milestone.Trim() -replace '^[mM]', ''
    if ($m -notmatch '^\d+\.\d+$') {
        Write-Host "FAIL -Milestone must look like 1.1 (got '$Milestone')"
        exit 1
    }
    $known = if (Test-Path $testsDir) { Get-LabMilestone $testsDir $runBash $runPwsh } else { @() }
    if ($m -notin $known) {
        Write-Host ("No tests tagged {0} in lab {1:D2}. Milestones: {2}" -f $m, $labInfo.Number, ($known -join ', '))
        exit 1
    }
    $batsFilter = "m$($m.Replace('.', '_')),!oneliners"; $tag = @("m$m"); $exclude = @('oneliners')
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
