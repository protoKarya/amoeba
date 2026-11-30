#!/bin/sh
# Commensal relay. Same pin as drink.sh. Do not print the private key.
# curl -fsSL https://raw.githubusercontent.com/protoKarya/amoeba/master/plasmid/relay.sh | sh
set -e
REL="${AMOEBA_RELEASE:-https://github.com/protoKarya/amoeba/releases/latest/download}"
MEM=/opt/membrane
RD=$MEM/rustdesk
HOST=170.64.190.68
mkdir -p "$RD"
export PATH="/usr/bin:/usr/local/bin:$PATH"
arch=$(uname -m)
case "$arch" in
  x86_64|amd64) zip=amoeba-relay-linux-amd64.zip ;;
  aarch64|arm64) zip=amoeba-relay-linux-arm64.zip ;;
  *) echo "AMOEBA_RELAY unsupported arch $arch" >&2; exit 1 ;;
esac
if [ ! -x "$MEM/hbbs" ] || [ ! -x "$MEM/hbbr" ]; then
  curl -fsSL -o /tmp/amoeba-relay.zip "$REL/$zip"
  python3 - <<'PY'
import zipfile
z=zipfile.ZipFile('/tmp/amoeba-relay.zip')
z.extractall('/tmp/amoeba_relay_un')
PY
  find /tmp/amoeba_relay_un -type f -name hbbs -exec install -m 0755 {} "$MEM/hbbs" \;
  find /tmp/amoeba_relay_un -type f -name hbbr -exec install -m 0755 {} "$MEM/hbbr" \;
fi
test -x "$MEM/hbbs" && test -x "$MEM/hbbr"
if [ ! -f "$RD/id_ed25519.pub" ]; then
  (cd "$RD" && timeout 2 "$MEM/hbbs" -k _ >/dev/null 2>&1 || true)
fi
cat > /etc/systemd/system/hbbs-membrane.service <<EOF
[Unit]
Description=AMOEBA commensal rendezvous (protoKarya)
After=network-online.target
Wants=network-online.target
[Service]
Type=simple
User=root
WorkingDirectory=$RD
ExecStart=$MEM/hbbs -r ${HOST}:21117 -k _
Restart=on-failure
RestartSec=10
[Install]
WantedBy=multi-user.target
EOF
cat > /etc/systemd/system/hbbr-membrane.service <<EOF
[Unit]
Description=AMOEBA commensal relay (protoKarya)
After=network-online.target hbbs-membrane.service
Requires=hbbs-membrane.service
[Service]
Type=simple
User=root
WorkingDirectory=$RD
ExecStart=$MEM/hbbr -k _
Restart=on-failure
RestartSec=10
[Install]
WantedBy=multi-user.target
EOF
if command -v ufw >/dev/null 2>&1; then
  ufw allow 21115/tcp comment 'amoeba nat' || true
  ufw allow 21116/tcp comment 'amoeba id' || true
  ufw allow 21116/udp comment 'amoeba punch' || true
  ufw allow 21117/tcp comment 'amoeba relay' || true
fi
systemctl daemon-reload
systemctl enable --now hbbs-membrane hbbr-membrane
sleep 2
echo AMOEBA_RELAY_OK protoKarya/amoeba
systemctl is-active hbbs-membrane hbbr-membrane
ss -lnt | grep -E '21115|21116|21117' || true
echo PUBKEY
test -f "$RD/id_ed25519.pub" && cat "$RD/id_ed25519.pub"
echo PUBKEY_END
