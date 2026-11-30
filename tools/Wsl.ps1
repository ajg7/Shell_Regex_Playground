function Get-WslDistro {
    if ($env:PLAYGROUND_WSL_DISTRO) { $env:PLAYGROUND_WSL_DISTRO } else { 'Ubuntu' }
}

function Test-Wsl {
    param(
        [string[]]$Arguments = @('-d', (Get-WslDistro), '-e', 'true'),
        [int]$TimeoutMs = 20000,
        [string]$FilePath = 'wsl.exe'
    )
    $psi = [Diagnostics.ProcessStartInfo]::new($FilePath)
    foreach ($a in $Arguments) { $psi.ArgumentList.Add($a) }
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    try {
        $p = [Diagnostics.Process]::Start($psi)
    } catch {
        return $false
    }
    try {
        $null = $p.StandardOutput.ReadToEndAsync()
        $null = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit($TimeoutMs)) {
            try { $p.Kill($true) } catch { }
            return $false
        }
        $p.WaitForExit()
        return ($p.ExitCode -eq 0)
    } finally {
        $p.Dispose()
    }
}
