
param(
    [ValidateSet("stable", "beta")]
    [string]$Channel = "stable"
)

$ErrorActionPreference = "Stop"

$Repo = "nanoctf/ctfbox"

# Installation directory
$InstallRoot = if ($env:CTFBOX_INSTALL_DIR) {
    $env:CTFBOX_INSTALL_DIR
} else {
    Join-Path $env:LOCALAPPDATA "CTFBOX"
}

$InstallDir = Join-Path $InstallRoot "nano-cli"
$AppsDir = Join-Path $InstallDir "Apps"

# Detect architecture
$Arch = switch ([Runtime.InteropServices.RuntimeInformation]::OSArchitecture) {
    "X64"   { "amd64" }
    "X86"   { "386" }
    "Arm64" { "arm64" }
    default { throw "Unsupported architecture." }
}

$Headers = @{
    "User-Agent" = "CTFBOX-Installer"
    "Accept" = "application/vnd.github+json"
}

# Resolve release
Write-Host "Checking for the latest $Channel release..."

if ($Channel -eq "stable") {
    $Release = Invoke-RestMethod `
        -Uri "https://api.github.com/repos/$Repo/releases/latest" `
        -Headers $Headers
} else {
    $Releases = Invoke-RestMethod `
        -Uri "https://api.github.com/repos/$Repo/releases?per_page=100" `
        -Headers $Headers

    $Release = $Releases |
        Where-Object { $_.prerelease -eq $true } |
        Sort-Object published_at |
        Select-Object -Last 1
}

if (-not $Release) {
    throw "No $Channel release found."
}

$Tag = $Release.tag_name
$Archive = "ctfbox_windows_${Arch}.zip"
$Base = "https://github.com/$Repo/releases/download/$Tag"

# Temporary workspace
$Temp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $Temp | Out-Null

try {
    $Zip = Join-Path $Temp $Archive
    $Checksums = Join-Path $Temp "checksums.txt"

    Write-Host "Downloading CTFBOX $Tag for Windows/$Arch..."

    # Download release archive and checksums
    Invoke-WebRequest `
        -Uri "$Base/$Archive" `
        -OutFile $Zip

    Invoke-WebRequest `
        -Uri "$Base/checksums.txt" `
        -OutFile $Checksums

    # Verify checksum
    $Line = Get-Content $Checksums |
        Where-Object {
            $_ -match "\s+$([regex]::Escape($Archive))$"
        } |
        Select-Object -First 1

    if (-not $Line) {
        throw "Archive missing from checksums."
    }

    $Expected = ($Line -split "\s+")[0].ToLower()
    $Actual = (Get-FileHash $Zip -Algorithm SHA256).Hash.ToLower()

    if ($Actual -ne $Expected) {
        throw "SHA-256 verification failed."
    }

    Write-Host "Checksum verified."

    # Extract archive
    Expand-Archive `
        -Path $Zip `
        -DestinationPath $Temp `
        -Force

    $BinaryDir = Join-Path $Temp "bin"

    # Validate all binaries before installation
    $Tools = @(
        "nan",
        "ffuf",
        "hash-identify",
        "subfinder",
        "httpx"
    )

    foreach ($Tool in $Tools) {
        $Source = Join-Path $BinaryDir "$Tool.exe"

        if (-not (Test-Path $Source -PathType Leaf)) {
            throw "Missing binary: $Tool.exe"
        }
    }

    # Create installation directories
    New-Item `
        -ItemType Directory `
        -Force `
        -Path $InstallDir, $AppsDir |
        Out-Null

    # Install main CLI
    Copy-Item `
        -Path (Join-Path $BinaryDir "nan.exe") `
        -Destination (Join-Path $InstallDir "nan.exe") `
        -Force

    # Install standalone applications
    foreach ($Tool in @(
        "ffuf",
        "hash-identify",
        "subfinder",
        "httpx"
    )) {
        Copy-Item `
            -Path (Join-Path $BinaryDir "$Tool.exe") `
            -Destination (Join-Path $AppsDir "$Tool.exe") `
            -Force
    }

    # Persist both directories in the user's PATH
    $UserPath = [Environment]::GetEnvironmentVariable(
        "Path",
        "User"
    )

    $PathEntries = @(
        $UserPath -split ";" |
        Where-Object { $_ -and $_.Trim() }
    )

    foreach ($Directory in @($InstallDir, $AppsDir)) {
        $Exists = $PathEntries | Where-Object {
            $_.TrimEnd("\") -ieq $Directory.TrimEnd("\")
        }

        if (-not $Exists) {
            $PathEntries += $Directory
        }
    }

    [Environment]::SetEnvironmentVariable(
        "Path",
        ($PathEntries -join ";"),
        "User"
    )

    # Update current PowerShell session
    $env:Path = "$InstallDir;$AppsDir;$env:Path"

    Write-Host ""
    Write-Host "===================================="
    Write-Host "       CTFBOX INSTALL COMPLETE"
    Write-Host "===================================="
    Write-Host ""
    Write-Host "Version: $Tag"
    Write-Host "Channel: $Channel"
    Write-Host ""
    Write-Host "CLI:     $InstallDir"
    Write-Host "Apps:    $AppsDir"
    Write-Host ""
    Write-Host "Installed tools:"
    Write-Host "  nan"
    Write-Host "  ffuf"
    Write-Host "  hash-identify"
    Write-Host "  subfinder"
    Write-Host "  httpx"
    Write-Host ""
    Write-Host "Both directories have been added to your user PATH."
    Write-Host "Restart other terminal sessions to apply PATH changes."
    Write-Host ""
    Write-Host "Run: nan --help"
}
finally {
    Remove-Item `
        -Path $Temp `
        -Recurse `
        -Force `
        -ErrorAction SilentlyContinue
}
