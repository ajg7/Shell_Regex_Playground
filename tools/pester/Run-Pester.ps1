param(
    [Parameter(Mandatory)][string]$Paths,
    [string]$Tag,
    [string]$ExcludeTag,
    [string]$MinimumVersion = '5.6'
)

$split = { param($s) @($s -split '\|' | Where-Object { $_ }) }

try {
    Import-Module Pester -MinimumVersion $MinimumVersion -MaximumVersion 5.99 -ErrorAction Stop
    $cfg = New-PesterConfiguration
    $cfg.Run.Path = & $split $Paths
    $cfg.Run.PassThru = $true
    $cfg.Output.Verbosity = 'Detailed'
    if ($Tag) { $cfg.Filter.Tag = & $split $Tag }
    if ($ExcludeTag) { $cfg.Filter.ExcludeTag = & $split $ExcludeTag }
    Write-Host "== pester: $((& $split $Paths) -join ' ') =="
    $result = Invoke-Pester -Configuration $cfg -ErrorAction Stop
} catch {
    Write-Host "FAIL Pester 5.x could not run: $($_.Exception.Message) → fix: Install-Module Pester -RequiredVersion 5.7.1 -Scope CurrentUser -Force -SkipPublisherCheck"
    exit 1
}

if (-not $result -or $result.FailedCount -gt 0 -or $result.FailedBlocksCount -gt 0 -or $result.FailedContainersCount -gt 0) {
    exit 1
}
if (($result.PassedCount + $result.FailedCount) -eq 0) {
    $filter = if ($Tag) { " tagged $($Tag -replace '\|', ', ')" } else { '' }
    Write-Host "FAIL no Pester tests ran$filter → check the -Milestone or the test files' -Tag values"
    exit 1
}
exit 0
