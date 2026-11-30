BeforeAll {
    Import-Module "$PSScriptRoot/../../../tools/pester/Common.psm1" -Force
    $script:labDir = (Resolve-Path "$PSScriptRoot/..").Path
    $script:tool = Join-Path $script:labDir 'pwsh/Inspect-Box.ps1'

    function Set-Mtime([string]$rel, [string]$when) {
        (Get-Item -LiteralPath (Join-Path $script:sandbox $rel)).LastWriteTime = [datetime]$when
    }
}

Describe 'Inspect-Box' {
    BeforeEach {
        $script:sandbox = New-LabSandbox -LabDir $script:labDir
        Get-ChildItem -LiteralPath $script:sandbox -Recurse -File -Force |
            ForEach-Object { $_.LastWriteTime = [datetime]'2026-01-01 00:00' }
        Set-Mtime 'box/box3/b.log' '2026-03-01 09:13'
        Set-Mtime 'box/box1/notes.txt' '2026-03-01 08:13'
        Set-Mtime 'box/box2/Route 1/Old Rod.txt' '2026-03-01 07:13'
        Set-Mtime 'box/box2/save.dat' '2026-03-01 06:13'
        Set-Mtime 'box/box1/pikachu.png' '2026-03-01 05:13'
        Set-Mtime 'box/box3/a.log' '2026-03-01 04:13'
    }

    It 'm1.1 counts by extension' -Tag 'm1.1' {
        $rows = @(& $script:tool -Mode ext -Path $script:sandbox)
        $actual = ($rows | ForEach-Object { "$($_.Count) $($_.Extension)" }) -join "`n"
        $expected = ('4 txt', '3 (none)', '2 log', '2 png', '1 dat', '1 gz') -join "`n"
        $actual | Should -Be $expected
        foreach ($row in $rows) {
            $type = if ($null -eq $row.Count) { 'nothing' } else { $row.Count.GetType().Name }
            $type | Should -BeIn 'Int32', 'Int64' -Because "Count must be a number, not text: return the object's value, don't format it"
        }
    }

    It 'm1.1 uppercase extensions are lowercased' -Tag 'm1.1' {
        $only = Join-Path $TestDrive 'only-potion'
        New-Item -ItemType Directory -Path $only | Out-Null
        Copy-Item -LiteralPath (Join-Path $script:sandbox 'box/box2/potion.TXT') -Destination $only
        $rows = @(& $script:tool -Mode ext -Path $only)
        ($rows | ForEach-Object { "$($_.Count) $($_.Extension)" }) -join "`n" | Should -Be '1 txt'
    }

    It 'm1.2 biggest defaults to 5' -Tag 'm1.2' {
        $rows = @(& $script:tool -Mode biggest -Path $script:sandbox)
        $actual = ($rows | ForEach-Object { "$($_.Bytes) $(ConvertTo-RelText $_.Path)" }) -join "`n"
        $expected = @(
            '2048 box/box2/save.dat'
            '1200 box/box1/pikachu.png'
            '900 box/box3/archive.tar.gz'
            '800 box/box1/eevee.png'
            '300 box/box2/Route 1/Old Rod.txt'
        ) -join "`n"
        $actual | Should -Be $expected
        foreach ($row in $rows) {
            $row.Bytes | Should -BeOfType [long] -Because "Bytes must be a [long], not text: return the object's value, don't format it"
        }
    }

    It 'm1.2 ties break by path' -Tag 'm1.2' {
        $rows = @(& $script:tool -Mode biggest -Path (Join-Path $script:sandbox 'box/box3') -Top 2)
        $actual = ($rows | ForEach-Object { "$($_.Bytes) $(ConvertTo-RelText $_.Path)" }) -join "`n"
        $actual | Should -Be (('900 archive.tar.gz', '70 a.log') -join "`n")
    }

    It 'm1.3 newest 3' -Tag 'm1.3' {
        $rows = @(& $script:tool -Mode newest -Path $script:sandbox -Top 3)
        $actual = ($rows | ForEach-Object { '{0:yyyy-MM-dd HH:mm} {1}' -f [datetime]$_.LastWriteTime, (ConvertTo-RelText $_.Path) }) -join "`n"
        $expected = @(
            '2026-03-01 09:13 box/box3/b.log'
            '2026-03-01 08:13 box/box1/notes.txt'
            '2026-03-01 07:13 box/box2/Route 1/Old Rod.txt'
        ) -join "`n"
        $actual | Should -Be $expected
        foreach ($row in $rows) {
            $row.LastWriteTime | Should -BeOfType [datetime] -Because "LastWriteTime must be a [datetime], not text: return the object's value, don't format it"
        }
    }

    It 'm1.4 folder with spaces' -Tag 'm1.4' {
        $rows = @(& $script:tool -Mode ext -Path (Join-Path $script:sandbox 'box/box2/Route 1'))
        ($rows | ForEach-Object { "$($_.Count) $($_.Extension)" }) -join "`n" | Should -Be '1 txt'
    }

    It 'm1.4 brackets in names' -Tag 'm1.4' {
        $rows = @(& $script:tool -Mode biggest -Path (Join-Path $script:sandbox 'box/box2'))
        $actual = ($rows | ForEach-Object { "$($_.Bytes) $(ConvertTo-RelText $_.Path)" }) -join "`n"
        $actual | Should -Match ([regex]::Escape('120 [shiny] charm.txt'))
    }

    It 'm1.4 missing folder' -Tag 'm1.4' {
        $missing = Join-Path $TestDrive 'no-such-box'
        $r = Invoke-ToolChild -ScriptPath $script:tool -Mode ext -Path $missing
        $r.ExitCode | Should -Be 1 -Because 'a missing folder must exit 1'
        $r.Stderr | Should -Match 'no such folder' -Because 'the error must say "no such folder"'
        $r.Stdout | Should -BeNullOrEmpty -Because 'nothing may be returned for a missing folder'
    }

    It 'm1.4 empty folder' -Tag 'm1.4' {
        $empty = Join-Path $TestDrive 'empty-box'
        New-Item -ItemType Directory -Path $empty | Out-Null
        $r = Invoke-ToolChild -ScriptPath $script:tool -Mode biggest -Path $empty
        $r.ExitCode | Should -Be 0
        $r.Stdout | Should -BeNullOrEmpty -Because 'an empty folder has nothing to report'
    }

    It 'm1.4 bad mode' -Tag 'm1.4' {
        $r = Invoke-ToolChild -ScriptPath $script:tool -Mode frobnicate -Path $script:sandbox
        $r.ExitCode | Should -Be 1 -Because 'a bad mode must exit 1'
        $r.Stderr | Should -Match 'ext'
        $r.Stderr | Should -Match 'biggest'
        $r.Stderr | Should -Match 'newest'
        $r.Stdout | Should -BeNullOrEmpty -Because 'the error goes to the error stream, not the output'
    }

    It 'm1.4 missing -Path' -Tag 'm1.4' {
        $r = Invoke-ToolChild -ScriptPath $script:tool -Mode ext
        $r.ExitCode | Should -Be 1 -Because 'running without -Path must exit 1'
        $r.Stderr | Should -Not -BeNullOrEmpty -Because 'running without -Path must Write-Error'
        $r.Stdout | Should -BeNullOrEmpty -Because 'nothing may be returned without -Path'
    }
}
