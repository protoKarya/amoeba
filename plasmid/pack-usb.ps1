# Fill a USB or pile folder with offline AMOEBA inject. Never copies private keys.
param(
  [Parameter(Mandatory = $true)][string]$Dest
)
$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Rel = 'https://github.com/protoKarya/amoeba/releases/latest/download'
New-Item -ItemType Directory -Force -Path $Dest | Out-Null
Copy-Item -Force (Join-Path $Here 'usb\START.ps1') (Join-Path $Dest 'START.ps1')
Copy-Item -Force (Join-Path $Here 'usb\START.bat') (Join-Path $Dest 'START.bat')
Copy-Item -Force (Join-Path $Here 'usb\START.sh') (Join-Path $Dest 'START.sh')
Copy-Item -Force (Join-Path $Here 'usb\README.txt') (Join-Path $Dest 'README.txt')
Copy-Item -Force (Join-Path $Here 'VERSION') (Join-Path $Dest 'VERSION')
Copy-Item -Force (Join-Path $Here 'RustDesk2.toml') (Join-Path $Dest 'RustDesk2.toml')
foreach ($n in @(
    'amoeba-client-x86_64.exe',
    'amoeba-client-x86_64.deb',
    'amoeba-client-aarch64.deb',
    'amoeba-client-x86_64.AppImage',
    'amoeba-client-aarch64.AppImage'
  )) {
  $out = Join-Path $Dest $n
  if (-not (Test-Path $out)) {
    Write-Host "GET $n"
    Invoke-WebRequest -UseBasicParsing -Uri "$Rel/$n" -OutFile $out
  }
}
Write-Host "AMOEBA_USB_OK $Dest  (no private key, no relay)"
