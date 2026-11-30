BeforeAll {
    . (Join-Path $PSScriptRoot '..' 'Wsl.ps1')
}

Describe 'Get-WslDistro' {
    It 'defaults to Ubuntu and honours PLAYGROUND_WSL_DISTRO' {
        $saved = $env:PLAYGROUND_WSL_DISTRO
        try {
            $env:PLAYGROUND_WSL_DISTRO = $null
            Get-WslDistro | Should -Be 'Ubuntu'
            $env:PLAYGROUND_WSL_DISTRO = 'Other'
            Get-WslDistro | Should -Be 'Other'
        } finally {
            $env:PLAYGROUND_WSL_DISTRO = $saved
        }
    }
}

Describe 'Test-Wsl' {
    It 'is true for a command that exits 0' {
        Test-Wsl -Arguments @('-d', 'Ubuntu', '-e', 'true') | Should -BeTrue
    }

    It 'is false for a distro that does not exist' {
        Test-Wsl -Arguments @('-d', 'NoSuchDistro', '-e', 'true') | Should -BeFalse
    }

    It 'is false for a program that cannot start' {
        Test-Wsl -FilePath 'no-such-program-here.exe' -Arguments @() | Should -BeFalse
    }

    It 'gives up on a hung command at the timeout' {
        $sw = [Diagnostics.Stopwatch]::StartNew()
        $hang = @('-NoProfile', '-Command', '[Console]::In.ReadLine()')
        Test-Wsl -FilePath ([Environment]::ProcessPath) -Arguments $hang -TimeoutMs 1000 | Should -BeFalse
        $sw.Elapsed.TotalSeconds | Should -BeLessThan 8
    }
}
