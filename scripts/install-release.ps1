
param(
    [ValidateSet("stable", "beta")]
    [string]$Channel = "stable"
)

$ErrorActionPreference = "Stop"

$Repo = "nanoctf/ctfbox"
$InstallDir = if ($env:CTFBOX_INSTALL_DIR) {
    $env:CTFBOX_INSTALL_DIR
} else {
    Join-Path $HOME ".local\bin"
}

$Arch = switch ([Runtime.InteropServices.RuntimeInformation]::OSArchitecture) {
    "X64"   { "amd64" }
    "X86"   { "386" }
    "Arm64" { "arm64" }
    default { throw "Unsupported architecture." }
}

if ($Channel -eq "stable") {
    $Release = Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest"
} else {
    $Releases = Invoke-RestMethod "https://api.github.com/repos/$Repo/releases?per_page=100"
    $Release = $Releases |
        Where-Object { $_.prerelease } |
        Sort-Object published_at |
        Select-Object -Last 1
}

if (-not $Release) {
    throw "No $Channel release found."
}

$Tag = $Release.tag_name
$Archive = "ctfbox_windows_${Arch}.zip"
$Base = "https://github.com/$Repo/releases/download/$Tag"

$Temp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $Temp | Out-Null

try {
    $Zip = Join-Path $Temp $Archive
    $Checksums = Join-Path $Temp "checksums.txt"

    Invoke-WebRequest "$Base/$Archive" -OutFile $Zip
    Invoke-WebRequest "$Base/checksums.txt" -OutFile $Checksums

    $Line = Get-Content $Checksums |
        Where-Object { $_ -match "\s+$([regex]::Escape($Archive))$" } |
        Select-Object -First 1

    if (-not $Line) {
        throw "Archive missing from checksums."
    }

    $Expected = ($Line -split "\s+")[0]
    $Actual = (Get-FileHash $Zip -Algorithm SHA256).Hash.ToLower()

    if ($Actual -ne $Expected.ToLower()) {
        throw "SHA-256 verification failed."
    }

    Expand-Archive $Zip -DestinationPath $Temp

    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

    foreach ($Tool in @("nan", "ffuf", "hash-identify", "subfinder", "httpx")) {
        $Source = Join-Path $Temp "bin\$Tool.exe"

        if (-not (Test-Path $Source)) {
            throw "Missing binary: $Tool.exe"
        }

        Copy-Item $Source (Join-Path $InstallDir "$Tool.exe") -Force
    }

    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")

    if (($UserPath -split ";") -notcontains $InstallDir) {
        $NewPath = @($UserPath, $InstallDir) |
            Where-Object { $_ } |
            Select-Object -Unique

        [Environment]::SetEnvironmentVariable("Path", ($NewPath -join ";"), "User")
    }

    $env:Path = "$InstallDir;$env:Path"

    Write-Host "Installed CTFBOX $Tag into $InstallDir"
    Write-Host "Run: nan --help"
}
finally {
    Remove-Item $Temp -Recurse -Force -ErrorAction SilentlyContinue
}
