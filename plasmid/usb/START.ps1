# Offline AMOEBA inject. Double-click START.bat on a screened Windows gate.
# Private key never on this stick. Handshake VPS, punch LAN.
$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList @(
    '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $MyInvocation.MyCommand.Path
  )
  exit
}
$HostVps = '170.64.190.68'
$Key = 'XbkR1oIh3XMR8CwuDZq9GdKz3jQPneK0tY3Z2QVA0Y4='
$Toml = @"
rendezvous_server = '${HostVps}:21116'

[options]
custom-rendezvous-server = '${HostVps}'
relay-server = '${HostVps}'
key = '${Key}'
direct-server = 'Y'
enable-lan-discovery = 'Y'
direct-access-port = '21118'
allow-auto-disconnect = 'N'
verification-method = 'use-permanent-password'
allow-remote-config-modification = 'Y'
"@
$exe = Join-Path ${env:ProgramFiles} 'RustDesk\rustdesk.exe'
$local = @(
  (Join-Path $Here 'amoeba-client-x86_64.exe'),
  (Join-Path $Here '..\..\bin\amoeba\amoeba-client-x86_64.exe')
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not (Test-Path $exe)) {
  if (-not $local) { throw 'AMOEBA USB missing amoeba-client-x86_64.exe — this stick is empty of the client.' }
  Start-Process -FilePath $local -ArgumentList '--silent-install' -Wait
}
foreach ($dir in @(
    (Join-Path $env:APPDATA 'RustDesk\config'),
    (Join-Path $env:ProgramData 'RustDesk\config')
  )) {
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  Set-Content -Path (Join-Path $dir 'RustDesk2.toml') -Value $Toml -Encoding ascii
}
$gate = ($env:COMPUTERNAME).ToLower() -replace '\s', ''
if (-not (Test-Path $exe)) { $exe = Join-Path ${env:ProgramFiles} 'RustDesk\rustdesk.exe' }
if (Test-Path $exe) {
  & $exe --password $gate 2>$null | Out-Null
  Start-Process -FilePath $exe
  Start-Sleep -Seconds 2
  & $exe --service 2>$null | Out-Null
  $id = (& $exe --get-id 2>$null | Out-String).Trim()
  $msg = "AMOEBA_GATE_OK $gate`nprotoKarya/amoeba`n$id`npassword = hostname lowercase"
  Write-Host $msg
  Add-Type -AssemblyName PresentationFramework | Out-Null
  [System.Windows.MessageBox]::Show($msg, 'AMOEBA') | Out-Null
} else {
  Write-Host 'AMOEBA installed. Reboot this gate, then double-click START.bat again.'
  pause
}
