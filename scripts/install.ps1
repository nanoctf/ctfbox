
$ErrorActionPreference = "Stop"

$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

$Arch = switch ($env:PROCESSOR_ARCHITECTURE) {
    "AMD64" { "amd64" }
    "ARM64" { "arm64" }
    "x86"   { "386" }
    default { throw "Unsupported architecture: $env:PROCESSOR_ARCHITECTURE" }
}

$Source = Join-Path $Root "dist/staging/windows-$Arch/bin"
$BinDir = Join-Path $env:LOCALAPPDATA "CTFBOX/bin"

if (!(Test-Path $Source)) {
    throw "Build not found: $Source"
}

New-Item -ItemType Directory -Force -Path $BinDir | Out-Null

$Count = 0

Get-ChildItem -Path $Source -File -Filter "*.exe" | ForEach-Object {
    Copy-Item $_.FullName (Join-Path $BinDir $_.Name) -Force
    Write-Host "Installed: $($_.Name)"
    $Count++
}

if ($Count -eq 0) {
    throw "No executable binaries found."
}

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
$Paths = @($UserPath -split ";" | Where-Object { $_ })

if ($Paths -notcontains $BinDir) {
    $NewPath = (@($BinDir) + $Paths) -join ";"
    [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
}

Write-Host ""
Write-Host "Installed $Count binaries."
Write-Host "Location: $BinDir"
Write-Host "Restart your terminal to update PATH."
