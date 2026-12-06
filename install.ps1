<#
.SYNOPSIS
  KiLop OS (8sync) standalone installer for Windows x86_64 (PowerShell).

.DESCRIPTION
  Downloads the official prebuilt 8sync.exe binary via 8 Sync Dev's public
  release mirror (no GitHub login or Rust toolchain required), adds it to your
  user PATH, and verifies the installation.

  One-liner:
    irm https://get.8syncdev.com/install.ps1 | iex
#>
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Dir = Join-Path $env:LOCALAPPDATA "Programs\8sync"
New-Item -ItemType Directory -Force -Path $Dir | Out-Null

$Exe = Join-Path $Dir "8sync.exe"
$Tmp = "$Exe.tmp"
$Url = "https://staging-8syncdev-gate-e852.encr.app/billing/kilop/download/windows"

Write-Host ""
Write-Host "  KiLop OS (8sync) — Windows x86_64 Installer" -ForegroundColor Cyan
Write-Host "  Portal: https://get.8syncdev.com/vi/kilop" -ForegroundColor DarkGray
Write-Host ""
Write-Host "[1/3] Downloading latest 8sync.exe..." -ForegroundColor Yellow

try {
    Invoke-WebRequest -Uri $Url -OutFile $Tmp -UseBasicParsing
} catch {
    Write-Host "Primary redirector failed, trying GitHub Releases mirror..." -ForegroundColor DarkYellow
    $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/8-Sync-Dev/kilop-releases/releases/latest" -UseBasicParsing
    $asset = $rel.assets | Where-Object { $_.name -eq "8sync-x86_64-pc-windows-msvc.exe" -or ($_.name -like "8sync-v*-windows-x86_64.exe") } | Select-Object -First 1
    if (-not $asset) { throw "Could not locate Windows binary in 8-Sync-Dev/kilop-releases." }
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $Tmp -UseBasicParsing
}

Move-Item -Force $Tmp $Exe

Write-Host "[2/3] Ensuring $Dir is in user PATH..." -ForegroundColor Yellow
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $userPath) { $userPath = "" }
$entries = $userPath -split ";" | Where-Object { $_ -and $_.Trim() -ne "" }
if (-not ($entries -contains $Dir)) {
    $newPath = (($entries + $Dir) -join ";")
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
}
if (-not (($env:Path -split ";") -contains $Dir)) {
    $env:Path = "$Dir;$env:Path"
}

Write-Host "[3/3] Verifying installed binary..." -ForegroundColor Yellow
$ver = & $Exe --version
Write-Host ""
Write-Host "  Installed: $ver" -ForegroundColor Green
Write-Host "  Location : $Exe" -ForegroundColor Gray
Write-Host ""
Write-Host "  Next steps:" -ForegroundColor White
Write-Host "    1. Start KiLop HQ UI     : 8sync hq ui" -ForegroundColor Cyan
Write-Host "    2. GitHub Admin / Team   : 8sync hq license github" -ForegroundColor Cyan
Write-Host "    3. Activate License Key  : 8sync hq license activate KLOP-XXXX-XXXX-XXXX-XXXX" -ForegroundColor Cyan
Write-Host ""
