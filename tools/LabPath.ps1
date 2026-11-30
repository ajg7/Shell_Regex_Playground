function Resolve-Lab {
    param(
        [Parameter(Mandatory)][string]$Name,
        [string]$Root = (Split-Path -Parent $PSScriptRoot)
    )
    $labsDir = Join-Path $Root 'labs'
    $labs = @()
    if (Test-Path $labsDir) {
        $labs = @(Get-ChildItem $labsDir -Directory | Where-Object { $_.Name -match '^\d+(-.*)?$' } | Sort-Object Name)
    }
    $key = ($Name.Trim() -replace '\\', '/').TrimEnd('/') -replace '^(\./)?labs/', ''
    $match = if ($key -match '^\d+$') {
        $labs | Where-Object { [int]($_.Name -replace '^(\d+).*', '$1') -eq [int]$key } | Select-Object -First 1
    } else {
        $labs | Where-Object { $_.Name -eq $key } | Select-Object -First 1
    }
    if (-not $match) {
        throw "No lab '$Name'. Available: $(($labs | ForEach-Object Name) -join ', ')"
    }
    [pscustomobject]@{
        Dir    = $match.FullName
        Slug   = $match.Name
        Number = [int]($match.Name -replace '^(\d+).*', '$1')
    }
}
