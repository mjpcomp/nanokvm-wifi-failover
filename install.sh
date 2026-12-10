#!/usr/bin/env bash
set -e
BASE=https://raw.githubusercontent.com/mjpcomp/nanokvm-wifi-failover/main
[ "$(id -u)" = 0 ] || { echo "Run as root"; exit 1; }
fetch() {
    if command -v wget >/dev/null 2>&1; then wget -qO "$2" "$BASE/$1"
    else curl -fsSL -o "$2" "$BASE/$1"; fi
}
fetch wifi-watchdog.sh /usr/local/bin/wifi-watchdog.sh
fetch wifi-watchdog.service /etc/systemd/system/wifi-watchdog.service
fetch wifi-add.sh /usr/local/bin/wifi-add
chmod 755 /usr/local/bin/wifi-watchdog.sh /usr/local/bin/wifi-add
chmod 644 /etc/systemd/system/wifi-watchdog.service
systemctl daemon-reload
systemctl enable wifi-watchdog
systemctl restart wifi-watchdog
echo "Installed. Watchdog is active. Run 'wifi-add' to add a WiFi network."
