# Any Windows gate drinks protoKarya/amoeba. Never rustdesk/rustdesk.
# irm https://raw.githubusercontent.com/protoKarya/amoeba/master/plasmid/drink.ps1 | iex
$ErrorActionPreference = 'Stop'
$Rel = if ($env:AMOEBA_RELEASE) { $env:AMOEBA_RELEASE } else { 'https://github.com/protoKarya/amoeba/releases/latest/download' }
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
if (-not (Test-Path $exe)) {
  $deb = Join-Path $env:TEMP 'amoeba-client-x86_64.exe'
  Invoke-WebRequest -UseBasicParsing -Uri "$Rel/amoeba-client-x86_64.exe" -OutFile $deb
  Start-Process -FilePath $deb -ArgumentList '--silent-install' -Wait
}
foreach ($dir in @(
    (Join-Path $env:APPDATA 'RustDesk\config'),
    (Join-Path $env:ProgramData 'RustDesk\config')
  )) {
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  Set-Content -Path (Join-Path $dir 'RustDesk2.toml') -Value $Toml -Encoding ascii
}
$gate = ($env:COMPUTERNAME).ToLower() -replace '\s', ''
if (Test-Path $exe) {
  & $exe --password $gate 2>$null | Out-Null
  & $exe --service 2>$null | Out-Null
  $id = & $exe --get-id 2>$null
  Write-Host "AMOEBA_GATE_OK $gate protoKarya/amoeba $HostVps $id"
} else {
  Write-Host "AMOEBA_GATE_OK $gate protoKarya/amoeba $HostVps (binary after reboot)"
}
