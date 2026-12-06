# Open Roblox Studio on the build that is about to ship, ready for the runtime
# playtest.
#
# It opens the LOCAL staging.rbxl rather than the cloud place. That is
# deliberate: the roblox-studio: protocol handler was tried twice on 2026-08-30
# and both times opened a generic "Roblox Studio" window that never loaded the
# place (the first attempt triggered a 70-second installer check), and the MCP
# never saw it. Opening the file by path worked first time, every time, and
# attaches to the MCP within about a minute.
#
# The bytes are identical to what `stage` published, so the playtest still covers
# exactly what ships — the gate proves it by matching the build's sha256.
param(
  [string]$Rbxl = "$PSScriptRoot\..\games\gauntlet\releases\staging.rbxl",
  [int]$WaitSeconds = 90
)
$ErrorActionPreference = 'Stop'

$Rbxl = (Resolve-Path $Rbxl).Path
$exe = (Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions" -Directory |
        ForEach-Object { Join-Path $_.FullName 'RobloxStudioBeta.exe' } |
        Where-Object { Test-Path $_ } | Select-Object -First 1)
if (-not $exe) { throw "RobloxStudioBeta.exe not found under $env:LOCALAPPDATA\Roblox\Versions" }

Write-Host "[studio] opening $Rbxl"
Start-Process -FilePath $exe -ArgumentList "`"$Rbxl`""

$deadline = (Get-Date).AddSeconds($WaitSeconds)
while ((Get-Date) -lt $deadline) {
  Start-Sleep -Seconds 5
  $w = Get-Process -Name RobloxStudioBeta -ErrorAction SilentlyContinue |
       Where-Object { $_.MainWindowTitle -like '*staging.rbxl*' }
  if ($w) {
    Write-Host "[studio] open (pid $($w[0].Id)). Confirm with list_roblox_studios — expect a 'staging.rbxl' entry."
    exit 0
  }
}
Write-Warning "[studio] no staging.rbxl window after ${WaitSeconds}s. Studio may be updating — wait and re-check, do not ship."
exit 1
