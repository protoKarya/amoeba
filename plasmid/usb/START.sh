#!/bin/sh
# Offline AMOEBA inject. On a screened Linux gate: bash START.sh
# Private key never on this stick. Handshake VPS, punch LAN.
set -e
HERE=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
if [ "$(id -u)" -ne 0 ]; then
  exec sudo sh "$0" "$@"
fi
HOST=170.64.190.68
KEY='XbkR1oIh3XMR8CwuDZq9GdKz3jQPneK0tY3Z2QVA0Y4='
arch=$(uname -m)
case "$arch" in
  x86_64|amd64) asset=amoeba-client-x86_64.deb ;;
  aarch64|arm64) asset=amoeba-client-aarch64.deb ;;
  *) echo "AMOEBA USB unsupported arch $arch" >&2; exit 1 ;;
esac
deb=""
for cand in "$HERE/$asset" "$HERE/../../bin/amoeba/$asset"; do
  if [ -f "$cand" ]; then deb=$cand; break; fi
done
if ! command -v rustdesk >/dev/null 2>&1; then
  if [ -z "$deb" ]; then echo "AMOEBA USB missing $asset" >&2; exit 1; fi
  apt-get install -y "$deb" || dpkg -i "$deb"
fi
toml() {
  mkdir -p "$1"
  cat > "$1/RustDesk2.toml" <<EOF
rendezvous_server = '${HOST}:21116'

[options]
custom-rendezvous-server = '${HOST}'
relay-server = '${HOST}'
key = '${KEY}'
direct-server = 'Y'
enable-lan-discovery = 'Y'
direct-access-port = '21118'
allow-auto-disconnect = 'N'
verification-method = 'use-permanent-password'
allow-remote-config-modification = 'Y'
EOF
}
toml /root/.config/rustdesk
for home in /home/*; do
  [ -d "$home" ] || continue
  toml "$home/.config/rustdesk"
  chown -R --reference="$home" "$home/.config/rustdesk" 2>/dev/null || true
done
GATE=$(hostname | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')
rustdesk --password "$GATE" >/dev/null 2>&1 || true
systemctl enable --now rustdesk 2>/dev/null || true
if [ -n "${DISPLAY-}" ] || [ -n "${WAYLAND_DISPLAY-}" ]; then
  rustdesk >/dev/null 2>&1 &
else
  rustdesk --service >/dev/null 2>&1 &
fi
ID=$(rustdesk --get-id 2>/dev/null || true)
echo "AMOEBA_GATE_OK $GATE protoKarya/amoeba"
echo "$ID"
echo "password = hostname lowercase"
if command -v zenity >/dev/null 2>&1; then
  zenity --info --title=AMOEBA --text="AMOEBA_GATE_OK $GATE\n$ID\npassword = hostname lowercase" || true
fi
