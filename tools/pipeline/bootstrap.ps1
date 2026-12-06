# Foreman bootstrap for Windows. Idempotent — safe to run before every build.
# Puts rojo.exe in pipeline\vendor\ rather than on the system PATH, so nothing
# outside this folder is touched.
$ErrorActionPreference = 'Stop'
$RojoVersion = '7.7.0'
$vendor = Join-Path $PSScriptRoot 'vendor'
New-Item -ItemType Directory -Force -Path $vendor | Out-Null
$rojo = Join-Path $vendor 'rojo.exe'

if (-not (Test-Path $rojo)) {
  Write-Host "[bootstrap] installing rojo $RojoVersion"
  $zip = Join-Path $env:TEMP 'rojo-win.zip'
  Invoke-WebRequest -UseBasicParsing -OutFile $zip `
    -Uri "https://github.com/rojo-rbx/rojo/releases/download/v$RojoVersion/rojo-$RojoVersion-windows-x86_64.zip"
  Expand-Archive -Path $zip -DestinationPath $vendor -Force
  Remove-Item $zip -Force
}


function Install-VendorTool([string]$Name, [string]$Url) {
  $exe = Join-Path $vendor "$Name.exe"
  if (Test-Path $exe) { return }
  Write-Host "[bootstrap] installing $Name"
  $zip = Join-Path $env:TEMP "$Name.zip"
  Invoke-WebRequest -UseBasicParsing -OutFile $zip -Uri $Url
  Expand-Archive -Path $zip -DestinationPath $vendor -Force
  Remove-Item $zip -Force
}
Install-VendorTool 'selene' 'https://github.com/Kampfkarren/selene/releases/download/0.29.0/selene-0.29.0-windows.zip'
Install-VendorTool 'stylua' 'https://github.com/JohnnyMorganz/StyLua/releases/download/v2.5.2/stylua-windows-x86_64.zip'
Write-Host "[bootstrap] selene $(& (Join-Path $vendor 'selene.exe') --version)"
Write-Host "[bootstrap] stylua $(& (Join-Path $vendor 'stylua.exe') --version)"

Write-Host "[bootstrap] rojo  $(& $rojo --version)"
Write-Host "[bootstrap] node  $(node --version)"
Write-Host '[bootstrap] ready'
