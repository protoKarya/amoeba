# AMOEBA plasmid — drink this, not vanilla RustDesk

eastGate, northGate, polaris, or any other mesh gate pulls **one pin** from [protoKarya/amoeba](https://github.com/protoKarya/amoeba). Client and relay versions live in `VERSION`. Handshake on golgiSydney. Punch on LAN.

## Any Linux gate

```sh
curl -fsSL https://raw.githubusercontent.com/protoKarya/amoeba/master/plasmid/drink.sh | sh
```

## Any Windows gate

```powershell
irm https://raw.githubusercontent.com/protoKarya/amoeba/master/plasmid/drink.ps1 | iex
```

## Relay (VPS only)

```sh
curl -fsSL https://raw.githubusercontent.com/protoKarya/amoeba/master/plasmid/relay.sh | sh
```

Do not run `relay.sh` on a homestead gate. That is the WAN mouth.

## Version lock

`VERSION` pins client + rustdesk-server together. GitHub release assets are named `amoeba-client-*` and `amoeba-relay-*` so a gate never talks to `github.com/rustdesk/*`.

The client bits are the AGPL RustDesk build at that pin, mirrored here until the amoeba ecoBin is the only binary. Source is this repo (fork) plus upstream tag in `VERSION`. Private key never ships in the plasmid. Password pattern is the gate hostname, lowercase.

## USB / pile (screened gates)

Offline. No GitHub. Plug lithoSpore or any stick packed by `plasmid/pack-usb.ps1`.

Windows: double-click `START.bat`
Linux: `bash START.sh`

Private key never on the stick. Do not pack `relay.sh` onto USB.

## After drink

- LAN discovery on
- Direct 21118
- Same-LAN peers hole-punch. Relay is fallback.
- Permanent password = gate name lowercase
