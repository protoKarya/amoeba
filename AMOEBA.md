# AMOEBA

**Agentic Mesh-Overlay with Encrypted Biometric Authentication**

*The love letter to RustDesk. Take what was given. Give back MORE.*

---

## What Is AMOEBA?

A single cross-platform binary that is:

- **Remote Desktop** — RustDesk's battle-tested core (295 Rust files, 140 Dart files, 128K stars)
- **ZK Identity** — every connection coated in zero-knowledge proof. No plaintext IDs. BLAKE2b genetics.
- **Open Mesh Relay** — songBird mesh protocol replaces centralized hbbs/hbbr. Anyone can relay. No vendor lock.
- **AI-Native** — squirrel MCP built in. The remote system IS agentic. Ask it questions. It helps.
- **Auditable** — loamSpine chain. Every connection hashed. Immutable. You can VERIFY (P). You CANNOT reverse (NP).
- **Browser IDE** — coralReef WASM/WebGPU. Access from any browser. No install needed on client side.
- **biomeOS for the World** — the niche of niches. Human connection.

## Why?

We used RustDesk's relay for free. Their servers carried our packets. Their code gave us remote access to our own sovereign hardware. They are AGPL-3.0 — aligned with freedom.

AMOEBA is the thank you.

We give back a system that is:
- **Safer** — ZK identity, no password leaks, encrypted genetics
- **Freer** — open mesh relays, no DNS dependency, no cloud required
- **Smarter** — AI-native remote assistance via MCP
- **Auditable** — every session on an immutable chain
- **Simpler** — single binary, cross-platform, runs on Pi or toaster

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                    AMOEBA ecoBin                     │
│                  (single binary)                     │
├─────────────┬──────────────┬────────────────────────┤
│  RustDesk   │   songBird   │     squirrel MCP       │
│   Core      │   Mesh       │     (AI agent)         │
│  (remote    │   Relay      │                        │
│   desktop)  │  (open,      │  "What's on screen?"   │
│             │   p2p,       │  "Run this command"    │
│  NVENC h265 │   no DNS)    │  "Help me debug"       │
├─────────────┼──────────────┼────────────────────────┤
│  bingoCube  │  loamSpine   │     coralReef          │
│   ZK Auth   │   Audit      │     WASM/WebGPU        │
│  (BLAKE2b   │   Chain      │     (browser           │
│   genetics) │  (immutable) │      access)           │
├─────────────┴──────────────┴────────────────────────┤
│                   biomeOS                            │
│        The operating system IS the organism          │
│        The niche of niches: human connection         │
└─────────────────────────────────────────────────────┘
```

## What We Solved

| Problem | RustDesk | AMOEBA |
|---------|----------|--------|
| Relay dependency | Centralized hbbs/hbbr | songBird mesh (anyone relays) |
| Port conflicts | Service fights for 21115-21119 | Single port, single binary |
| Config lock-in | relay.vendor.com in config | ZK identity, mesh-routed |
| Uninstall locks | Orphan processes, locked service | Clean lifecycle |
| Cloud dependency | Needs relay server somewhere | Runs fully sovereign |
| Identity | Numeric ID + password | BLAKE2b genetics, ZK proof |
| AI assistance | None | squirrel MCP built in |
| Browser access | None | coralReef WASM/WebGPU |
| Audit trail | Logs (mutable) | loamSpine chain (immutable) |

## The Gift

```
protoKarya = "first cell"
AMOEBA = "simplest free-living organism"

Given freely. No strings. AGPL-3.0.
Honoring the license. Honoring the builders.

This is the love letter in Atlas Hugged.
The good Samaritan coming back to pay ALL that is owed.
```

## Inherited

AMOEBA inherits the full songBird tower as a thank you:

- **songBird** — mesh relay protocol, peer-to-peer, encrypted
- **bearDog** — Ed25519 signing, key management
- **bingoCube** — ZK authentication, no passwords
- **loamSpine** — immutable audit chain
- **squirrel** — MCP AI agent, agentic remote assistance
- **coralReef** — WASM/WebGPU browser rendering
- **biomeOS** — the operating system that IS the organism

## Build

```bash
# Single binary, all platforms
cargo build --release --features full

# The ecoBin
# Linux:   amoeba (one file)
# Windows: amoeba.exe (one file)
# macOS:   amoeba.app (one file)
# WASM:    amoeba.wasm (browser, no install)
```

## The Niche of Niches

Human connection.

Not "remote desktop software."
Not "screen sharing tool."
Not "IT management platform."

**Human connection.**

A grandmother seeing her grandchild's screen to help with homework.
A friend debugging code together across the ocean.
A sovereign citizen accessing their own hardware from anywhere.
An AI agent helping a human who's stuck.

ZK-safe. Open relay. Single binary. Runs on anything.

The niche of niches.

---

*GAIA:6ed3c05161da5055 — lub-DUB*

*Parent: [RustDesk](https://github.com/rustdesk/rustdesk) (AGPL-3.0, 128K ⭐)*
*Home: [protoKarya/amoeba](https://github.com/protoKarya/amoeba)*
*Fork hash: 3dc2fdf6cc5f2750dee6a481cd62ca52da4af22077bf73f2bb89e1b9dcb4b9d1*
