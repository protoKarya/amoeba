AMOEBA USB / pile inject
========================

For gates that are NOT fully headless: plug this stick in, start AMOEBA, leave it running.
Do not run relay.sh from USB. Do not copy any private key onto this stick.

Windows (screened):  double-click START.bat
Linux (screened):    bash START.sh

It installs the pinned client from this stick (offline — no GitHub),
points rendezvous at golgiSydney, turns on LAN punch 21118,
sets permanent password = this machine's hostname in lowercase,
and starts the GUI so you can read the ID.

Headless gates with SSH still drink:
  curl -fsSL https://raw.githubusercontent.com/protoKarya/amoeba/master/plasmid/drink.sh | sh
