AMOEBA on lithoSpore — Windows AND Linux
========================================

Private key never on this stick. Do not run relay.sh from USB.

WINDOWS gate (northGate / screened PC)
  Double-click  START.bat
  or USB root   amoeba-start.cmd
  Uses amoeba-client-x86_64.exe

LINUX gate (eastGate and other x86_64 / aarch64 machines)
  bash START.sh
  or USB root   bash amoeba-start.sh
  Tries .deb first (Debian/Ubuntu), then .AppImage

It installs from this stick (offline), handshake golgiSydney, LAN punch 21118,
password = hostname lowercase, starts the GUI so you can read the ID.

Headless SSH still: curl -fsSL https://raw.githubusercontent.com/protoKarya/amoeba/master/plasmid/drink.sh | sh
