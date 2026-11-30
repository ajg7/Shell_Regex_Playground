$tmp = Join-Path ([IO.Path]::GetTempPath()) "lab01-experiment-$([guid]::NewGuid())"
New-Item -ItemType Directory -Path $tmp | Out-Null
Push-Location -LiteralPath $tmp
try {
    Set-Content -LiteralPath 'a.txt' -Value 'aaaa'
    Set-Content -LiteralPath 'b.txt' -Value 'aaaa'
    Set-Content -LiteralPath '[shiny] charm.txt' -Value 'aaaa'

    $name = 'Old Rod *.txt'

    function Show-Args {
        "argument count: $($args.Count)"
        foreach ($a in $args) { "[$a]" }
    }

    Write-Host '== 6: Show-Args $name =='
    Show-Args $name | Out-Host

    Write-Host '== 7: Get-ChildItem | Get-Member -MemberType Property | Select-Object -First 5 =='
    Get-ChildItem | Get-Member -MemberType Property | Select-Object -First 5 | Out-Host

    Write-Host "== 8: Get-ChildItem -Path '[shiny] charm.txt' =="
    try {
        $found = @(Get-ChildItem -Path '[shiny] charm.txt' -ErrorAction Stop)
        if ($found.Count -eq 0) { Write-Host '(nothing returned, no error)' } else { $found | Out-Host }
    } catch {
        Write-Host "(error) $($_.Exception.Message)"
    }

    Write-Host "== 9: Get-ChildItem -LiteralPath '[shiny] charm.txt' =="
    Get-ChildItem -LiteralPath '[shiny] charm.txt' | Out-Host
} finally {
    Pop-Location
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
