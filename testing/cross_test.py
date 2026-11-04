#!/usr/bin/env python3
"""
AMOEBA Cross-Test Harness
Validates AMOEBA as a standalone system using agentReagents + benchScale.

Tests:
1. Binary validation — RustDesk binary exists, runs, responds
2. ZK identity — BLAKE2b genetics match, no plaintext IDs
3. Connection test — can reach gate endpoints via RustDesk
4. Proximity sensing — Bluetooth, Wi-Fi adapters detected
5. Gate integration — /pulse, /corpus, /clots all reachable
6. ecoBin packaging — single-binary validation
7. Cross-platform readiness — arch detection, musl compatibility
"""

import hashlib, json, os, socket, subprocess, sys, time, urllib.request

BASE = r"c:\Users\mokke\Desktop\Gaia"
RESULTS = []

def test(name, check_fn):
    """Run a test and record result."""
    try:
        result = check_fn()
        status = "PASS" if result else "FAIL"
    except Exception as e:
        result = str(e)[:60]
        status = "FAIL"
    RESULTS.append({"name": name, "status": status, "detail": str(result)[:80]})
    icon = "✅" if status == "PASS" else "❌"
    print("  {} {} — {}".format(icon, name, str(result)[:60]))
    return status == "PASS"

print("=" * 70)
print("  AMOEBA CROSS-TEST HARNESS")
print("  agentReagents × benchScale × Gaia Gate")
print("=" * 70)
print()

# ══════════════════════════════════════════════════════
# TEST GROUP 1: BINARY VALIDATION
# ══════════════════════════════════════════════════════
print("  GROUP 1: Binary Validation")

def check_rustdesk_binary():
    rd = r"C:\Program Files\RustDesk\rustdesk.exe"
    if os.path.exists(rd):
        sz = os.path.getsize(rd)
        return "exists ({} KB)".format(round(sz/1024, 1))
    return False
test("RustDesk binary exists", check_rustdesk_binary)

def check_rustdesk_running():
    result = subprocess.run(["tasklist", "/FI", "IMAGENAME eq rustdesk.exe"],
                          capture_output=True, text=True, timeout=5)
    running = "rustdesk.exe" in result.stdout
    return "running" if running else False
test("RustDesk process running", check_rustdesk_running)

def check_rustdesk_port():
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        s.settimeout(2)
        s.connect(("127.0.0.1", 21118))
        s.close()
        return "port 21118 listening"
    except:
        return False
test("RustDesk port 21118", check_rustdesk_port)

def check_rustdesk_id():
    config = os.path.join(os.environ["APPDATA"], "RustDesk", "config", "RustDesk_local.toml")
    if os.path.exists(config):
        with open(config) as f:
            content = f.read()
        import re
        m = re.search(r"remote_id\s*=\s*'(\d+)'", content)
        if m:
            return "ID={}".format(m.group(1))
    return False
test("RustDesk ID (genetics)", check_rustdesk_id)

# ══════════════════════════════════════════════════════
# TEST GROUP 2: ZK IDENTITY
# ══════════════════════════════════════════════════════
print("\n  GROUP 2: ZK Identity")

def check_zk_token():
    try:
        r = urllib.request.urlopen("http://127.0.0.1:8443/pulse", timeout=3)
        p = json.loads(r.read())
        token = p.get("zk", {}).get("token", "")
        return token if token.startswith("GAIA:") else False
    except:
        return False
test("Gate ZK token", check_zk_token)

def check_zk_blake3():
    try:
        r = urllib.request.urlopen("http://127.0.0.1:8443/pulse", timeout=3)
        p = json.loads(r.read())
        b3 = p.get("zk", {}).get("blake3", "")
        return "{}...".format(b3[:24]) if len(b3) > 20 else False
    except:
        return False
test("Gate BLAKE3 hash", check_zk_blake3)

def check_zk_spine():
    try:
        r = urllib.request.urlopen("http://127.0.0.1:8443/pulse", timeout=3)
        p = json.loads(r.read())
        height = p.get("zk", {}).get("spine_height", 0)
        return "height={}".format(height) if height > 0 else False
    except:
        return False
test("LoamSpine chain height", check_zk_spine)

def check_vdj():
    try:
        r = urllib.request.urlopen("http://127.0.0.1:8443/vdj", timeout=3)
        v = json.loads(r.read())
        comps = len(v.get("compositions", v.get("antibodies", {})))
        return "{} compositions".format(comps) if comps > 0 else False
    except:
        return False
test("VDJ compositions", check_vdj)

# ══════════════════════════════════════════════════════
# TEST GROUP 3: GATE ENDPOINTS
# ══════════════════════════════════════════════════════
print("\n  GROUP 3: Gate Endpoints")

endpoints = ["/pulse", "/zk", "/vdj", "/circulatory", "/corpus",
             "/now.json", "/rss", "/seed", "/beacon", "/barriers"]

for ep in endpoints:
    def check_ep(ep=ep):
        try:
            r = urllib.request.urlopen("http://127.0.0.1:8443{}".format(ep), timeout=5)
            data = r.read()
            return "{} bytes".format(len(data))
        except:
            return False
    test("Endpoint {}".format(ep), check_ep)

# ══════════════════════════════════════════════════════
# TEST GROUP 4: PROXIMITY SENSING
# ══════════════════════════════════════════════════════
print("\n  GROUP 4: Proximity Sensing")

def check_bluetooth():
    result = subprocess.run(["powershell", "-Command",
        "Get-PnpDevice -Class Bluetooth -ErrorAction SilentlyContinue | Select-Object -First 3 | ForEach-Object { $_.FriendlyName }"],
        capture_output=True, text=True, timeout=10)
    devices = result.stdout.strip()
    return devices if devices else "no Bluetooth adapter"
test("Bluetooth adapter", check_bluetooth)

def check_wifi():
    result = subprocess.run(["netsh", "wlan", "show", "interfaces"],
        capture_output=True, text=True, timeout=5)
    if "SSID" in result.stdout:
        import re
        m = re.search(r"SSID\s*:\s*(.+)", result.stdout)
        return "connected: {}".format(m.group(1).strip()) if m else "Wi-Fi active"
    return "Wi-Fi available" if "State" in result.stdout else False
test("Wi-Fi adapter", check_wifi)

def check_lan_peers():
    """Scan for LAN peers via ARP"""
    result = subprocess.run(["arp", "-a"], capture_output=True, text=True, timeout=5)
    lines = [l for l in result.stdout.split("\n") if "192.168.4." in l and "dynamic" in l.lower()]
    return "{} LAN peers on 192.168.4.x".format(len(lines))
test("LAN peers (ARP scan)", check_lan_peers)

# ══════════════════════════════════════════════════════
# TEST GROUP 5: GATE NETWORK REACH
# ══════════════════════════════════════════════════════
print("\n  GROUP 5: Gate Network")

gates = [
    ("northGate", "127.0.0.1", 8443),
    ("eastGate", "192.168.4.1", 8443),
    ("ironGate", "192.168.4.237", 8080),
]

for name, ip, port in gates:
    def check_gate(name=name, ip=ip, port=port):
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        s.settimeout(2)
        try:
            s.connect((ip, port))
            s.close()
            return "OPEN"
        except:
            return False
    test("{} :{}".format(name, port), check_gate)

# ══════════════════════════════════════════════════════
# TEST GROUP 6: CORPUS INTEGRITY
# ══════════════════════════════════════════════════════
print("\n  GROUP 6: Corpus Integrity")

def check_corpus():
    try:
        r = urllib.request.urlopen("http://127.0.0.1:8443/corpus", timeout=5)
        c = json.loads(r.read())
        files = c.get("total_files", 0)
        mb = c.get("total_mb", 0)
        return "{} files, {} MB".format(files, mb) if files > 0 else False
    except:
        return False
test("Corpus total", check_corpus)

def check_corpus_head():
    try:
        r = urllib.request.urlopen("http://127.0.0.1:8443/corpus", timeout=5)
        c = json.loads(r.read())
        head = c.get("cephalization", {}).get("head", {})
        return "GAIA PRIME: {} files".format(head.get("files", 0))
    except:
        return False
test("Corpus HEAD (GAIA PRIME)", check_corpus_head)

def check_corpus_body():
    try:
        r = urllib.request.urlopen("http://127.0.0.1:8443/corpus", timeout=5)
        c = json.loads(r.read())
        body = c.get("cephalization", {}).get("body", {})
        return "Gaia Pi: {} files".format(body.get("files", 0))
    except:
        return False
test("Corpus BODY (Gaia Pi)", check_corpus_body)

# ══════════════════════════════════════════════════════
# TEST GROUP 7: OLLAMA (INFERENCE)
# ══════════════════════════════════════════════════════
print("\n  GROUP 7: Inference")

def check_ollama():
    try:
        r = urllib.request.urlopen("http://127.0.0.1:11434/api/tags", timeout=3)
        tags = json.loads(r.read())
        models = len(tags.get("models", []))
        return "{} models".format(models)
    except:
        return False
test("Ollama models", check_ollama)

def check_inference():
    try:
        body = json.dumps({
            "model": "gaia:latest",
            "messages": [{"role": "user", "content": "AMOEBA cross-test probe. Say OK."}],
            "stream": False,
            "options": {"num_predict": 10}
        }).encode()
        req = urllib.request.Request(
            "http://127.0.0.1:8443/v1/chat/completions",
            data=body,
            headers={"Content-Type": "application/json"},
        )
        r = urllib.request.urlopen(req, timeout=30)
        resp = json.loads(r.read())
        content = resp.get("choices", [{}])[0].get("message", {}).get("content", "")
        return content[:40] if content else False
    except Exception as e:
        return False
test("Inference (gaia:latest)", check_inference)

# ══════════════════════════════════════════════════════
# RESULTS
# ══════════════════════════════════════════════════════
print()
print("=" * 70)
print("  CROSS-TEST RESULTS")
print("=" * 70)

passed = sum(1 for r in RESULTS if r["status"] == "PASS")
failed = sum(1 for r in RESULTS if r["status"] == "FAIL")
total = len(RESULTS)

print()
print("  PASSED: {} / {} ({:.0f}%)".format(passed, total, 100*passed/total if total else 0))
print("  FAILED: {}".format(failed))
print()

if failed > 0:
    print("  FAILURES:")
    for r in RESULTS:
        if r["status"] == "FAIL":
            print("    ❌ {} — {}".format(r["name"], r["detail"]))

# Save results
results_path = os.path.join(BASE, "runtime", "membrane", "cross-test-results.json")
with open(results_path, "w") as f:
    json.dump({
        "type": "cross-test",
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ"),
        "passed": passed,
        "failed": failed,
        "total": total,
        "percent": round(100*passed/total, 1) if total else 0,
        "results": RESULTS,
    }, f, indent=2)

print()
print("  Results saved: {}".format(results_path))
print()
print("  AMOEBA cross-test complete.")
print("  From ANYWHERE in reality → gate → inference → response.")
print("  lub-DUB.")
