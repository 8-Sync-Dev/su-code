# Installs or updates kilop (the 8sync command) for the current Windows user:
#   irm https://8syncdev.com/kilop/install.ps1 | iex
& {
  $ErrorActionPreference = "Stop"
  $dir = Join-Path $env:LOCALAPPDATA "Programs\8sync"
  $exe = Join-Path $dir "8sync.exe"
  $new = Join-Path $dir "8sync.tmp.exe"
  $old = Join-Path $dir "8sync.old-$([DateTime]::Now.Ticks).exe"
  $url = "https://staging-8syncdev-gate-e852.encr.app/billing/kilop/download/windows"
  New-Item -ItemType Directory -Force -Path $dir | Out-Null

  Write-Host "Downloading kilop (8sync) for Windows x86_64..."
  try {
    Invoke-WebRequest -Uri $url -OutFile $new -UseBasicParsing
    & $new --version
    if ($LASTEXITCODE -ne 0) { throw "The downloaded file does not run." }
    # Windows cannot overwrite a running program but can rename it, so the old one steps aside first.
    if (Test-Path $exe) { Move-Item -Force $exe $old }
    try { Move-Item $new $exe } catch { if (Test-Path $old) { Move-Item $old $exe }; throw }
  } catch {
    Remove-Item -Force $new -ErrorAction SilentlyContinue
    throw "kilop was not installed; any earlier version is unchanged. $_"
  }
  # A copy still in use cannot be deleted; the next install removes it.
  Remove-Item -Force (Join-Path $dir "8sync.old-*.exe") -ErrorAction SilentlyContinue

  $paths = @("$([Environment]::GetEnvironmentVariable("Path", "User"))" -split ";" | Where-Object { $_ })
  if ($paths -notcontains $dir) {
    [Environment]::SetEnvironmentVariable("Path", (($paths + $dir) -join ";"), "User")
  }
  if (($env:Path -split ";") -notcontains $dir) { $env:Path = "$dir;$env:Path" }
  Write-Host "Installed kilop (8sync) to $exe. Run: 8sync hq ui"
}
