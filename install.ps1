# Wriggle installer for Windows. In PowerShell:
#   irm https://raw.githubusercontent.com/Ibi-bit/Wriggle/master/install.ps1 | iex
# Makes sure git and .NET are there, then runs install.sh with the bash that ships with Git.
& {
    $ErrorActionPreference = 'Stop'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    function Confirm-Step($question) {
        (Read-Host "  $question [Y/n]") -notmatch '^[Nn]'
    }

    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        if (-not (Get-Command winget -ErrorAction SilentlyContinue) -or -not (Confirm-Step "Wriggle needs Git. Install it now?")) {
            Write-Host "  Install Git from https://git-scm.com/download/win then run this again."
            return
        }
        winget install --id Git.Git -e --source winget
        $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
        if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
            Write-Host "  Open a new PowerShell window and run this again so it can find Git."
            return
        }
    }

    $sdks = if (Get-Command dotnet -ErrorAction SilentlyContinue) { dotnet --list-sdks } else { @() }
    if (-not ($sdks -match '^([89]|[1-9][0-9])\.')) {
        if (-not (Confirm-Step "Wriggle needs the .NET SDK. Install it now? (no admin rights needed)")) {
            Write-Host "  Install it from https://dotnet.microsoft.com/download then run this again."
            return
        }
        $dir = Join-Path $env:LOCALAPPDATA 'Microsoft\dotnet'
        $script = Join-Path ([IO.Path]::GetTempPath()) 'dotnet-install.ps1'
        Invoke-WebRequest -UseBasicParsing https://dot.net/v1/dotnet-install.ps1 -OutFile $script
        powershell -NoProfile -ExecutionPolicy Bypass -File $script -Channel LTS -InstallDir $dir
        $env:DOTNET_ROOT = $dir
        $env:Path = "$dir;$env:Path"
        $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
        if (($userPath -split ';') -notcontains $dir) {
            [Environment]::SetEnvironmentVariable('Path', "$dir;$userPath", 'User')
        }
        [Environment]::SetEnvironmentVariable('DOTNET_ROOT', $dir, 'User')
    }

    $root = Split-Path (Get-Command git).Source
    $bash = $null
    while ($root -and -not $bash) {
        $candidate = Join-Path $root 'bin\bash.exe'
        if (Test-Path $candidate) { $bash = $candidate } else { $root = Split-Path $root }
    }
    if (-not $bash) {
        Write-Host "  Couldn't find the bash that comes with Git. Reinstall Git from https://git-scm.com/download/win"
        return
    }

    $installer = Join-Path ([IO.Path]::GetTempPath()) 'wriggle-install.sh'
    Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/Ibi-bit/Wriggle/master/install.sh -OutFile $installer
    & $bash ($installer -replace '\\', '/')
    Remove-Item $installer
}
