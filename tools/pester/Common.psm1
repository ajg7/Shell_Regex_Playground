function New-LabSandbox {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$LabDir)
    $drive = $PSCmdlet.GetVariableValue('TestDrive')
    if (-not $drive) { throw 'TestDrive is not available, call New-LabSandbox from a Pester test' }
    $box = Join-Path $drive 'box-sandbox'
    New-Item -ItemType Directory -Path $box -Force | Out-Null
    $data = Join-Path $LabDir 'data'
    if (Test-Path $data) {
        Copy-Item -Path (Join-Path $data '*') -Destination $box -Recurse -Force
    }
    $box
}

function Get-OneLiner {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$LabDir,
        [Parameter(Mandatory)][int]$Number
    )
    $file = Join-Path $LabDir 'attempts' 'oneliners.ps1'
    $lines = @()
    $on = $false
    if (Test-Path $file) {
        foreach ($line in Get-Content $file) {
            if ($line -match '^# (\d+)[ \t\r]*$') {
                if ($on) { break }
                $on = ([int]$Matches[1] -eq $Number)
            } elseif ($on -and $line.Trim()) {
                $lines += $line
            }
        }
    }
    if (-not $lines) {
        throw "One-liner $Number is empty. Do task $Number in oneliners.md at the prompt, then paste your command under '# $Number'."
    }
    [scriptblock]::Create($lines -join "`n")
}

function Invoke-OneLiner {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$LabDir,
        [Parameter(Mandatory)][int]$Number,
        [Parameter(Mandatory)][string]$Sandbox
    )
    $sb = Get-OneLiner -LabDir $LabDir -Number $Number
    Push-Location $Sandbox
    try {
        , @(& $sb)
    } finally {
        Pop-Location
    }
}

function ConvertTo-RelText {
    param([string]$Text)
    ($Text -replace '\\', '/') -replace '^\./', ''
}

function Get-OneLinerLines {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$LabDir,
        [Parameter(Mandatory)][int]$Number,
        [Parameter(Mandatory)][string]$Sandbox
    )
    $out = Invoke-OneLiner -LabDir $LabDir -Number $Number -Sandbox $Sandbox
    @($out | ForEach-Object { ConvertTo-RelText "$_".Trim() })
}

function Invoke-ToolChild {
    param([string]$ScriptPath)
    $pwshExe = [Environment]::ProcessPath
    $out = & $pwshExe -NoProfile -File $ScriptPath @args 2>&1
    $code = $LASTEXITCODE
    [pscustomobject]@{
        ExitCode = $code
        Stdout   = @($out | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
        Stderr   = (@($out | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] }) | ForEach-Object { "$_" }) -join "`n"
    }
}

Export-ModuleMember -Function New-LabSandbox, Get-OneLiner, Invoke-OneLiner, ConvertTo-RelText, Get-OneLinerLines, Invoke-ToolChild
