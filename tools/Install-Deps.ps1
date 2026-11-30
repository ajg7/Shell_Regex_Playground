$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

$deps = [ordered]@{
    'bats-core'    = 'v1.11.0'
    'bats-support' = 'v0.3.0'
    'bats-assert'  = 'v2.1.0'
    'bats-file'    = 'v0.4.0'
}

New-Item -ItemType Directory -Force (Join-Path $root 'tools/vendor') | Out-Null

foreach ($repo in $deps.Keys) {
    if (Test-Path (Join-Path $root "tools/vendor/$repo")) {
        Write-Host "SKIP $repo (exists)"
        continue
    }
    wsl -d Ubuntu --cd $root -- git clone --depth 1 --branch $deps[$repo] "https://github.com/bats-core/$repo.git" "tools/vendor/$repo"
    if ($LASTEXITCODE -ne 0) { throw "clone failed: $repo" }
    Write-Host "OK $repo $($deps[$repo])"
}
