#!/bin/sh
# Linux AMOEBA inject. eastGate and other screened Linux gates: bash START.sh
# Private key never on this stick. Handshake VPS, punch LAN.
set -e
HERE=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
if [ "$(id -u)" -ne 0 ]; then
  exec sudo -E sh "$0" "$@"
fi
HOST=170.64.190.68
KEY='XbkR1oIh3XMR8CwuDZq9GdKz3jQPneK0tY3Z2QVA0Y4='
arch=$(uname -m)
case "$arch" in
  x86_64|amd64) debn=amoeba-client-x86_64.deb; appn=amoeba-client-x86_64.AppImage ;;
  aarch64|arm64) debn=amoeba-client-aarch64.deb; appn=amoeba-client-aarch64.AppImage ;;
  *) echo "AMOEBA USB unsupported Linux arch $arch" >&2; exit 1 ;;
esac
findf() { for c in "$HERE/$1" "$HERE/../../bin/amoeba/$1"; do [ -f "$c" ] && { echo "$c"; return; }; done; return 1; }
if ! command -v rustdesk >/dev/null 2>&1; then
  deb=$(findf "$debn" || true)
  app=$(findf "$appn" || true)
  if [ -n "$deb" ] && command -v dpkg >/dev/null 2>&1; then
    apt-get install -y "$deb" 2>/dev/null || dpkg -i "$deb" || true
  fi
  if ! command -v rustdesk >/dev/null 2>&1 && [ -n "$app" ]; then
    chmod +x "$app"
    mkdir -p /usr/local/bin
    cp -f "$app" /usr/local/bin/rustdesk
    chmod +x /usr/local/bin/rustdesk
    export PATH="/usr/local/bin:$PATH"
  fi
fi
command -v rustdesk >/dev/null 2>&1 || { echo "AMOEBA USB missing Linux client ($debn / $appn)" >&2; exit 1; }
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
echo "AMOEBA_GATE_OK $GATE protoKarya/amoeba LINUX $arch"
echo "$ID"
echo "password = hostname lowercase"
if command -v zenity >/dev/null 2>&1; then
  zenity --info --title=AMOEBA --text="AMOEBA_GATE_OK $GATE LINUX\n$ID\npassword = hostname lowercase" || true
fi
