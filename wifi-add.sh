#!/usr/bin/env bash
# Interactively add a WiFi network to /etc/wpa_supplicant.conf
VERSION=20261210001
CONF=/etc/wpa_supplicant.conf
IFACE=wlan0

[ "$1" = "--version" ] && { echo "wifi-add $VERSION"; exit 0; }
[ "$(id -u)" = 0 ] || { echo "Run as root"; exit 1; }
[ -f "$CONF" ] || { echo "$CONF not found"; exit 1; }

read -r -p "Network name (SSID): " ssid
[ -n "$ssid" ] || { echo "SSID is required"; exit 1; }

read -r -p "Hidden network? [y/N]: " hid

echo "Security:"
echo "  1) WPA2"
echo "  2) WPA3"
echo "  3) WPA2/WPA3 mixed"
echo "  4) Open (no password)"
read -r -p "Choice [1]: " sec

case "${sec:-1}" in
    1) km="WPA-PSK"; pmf="" ;;
    2) km="SAE"; pmf="ieee80211w=2" ;;
    3) km="WPA-PSK SAE"; pmf="ieee80211w=1" ;;
    4) km="NONE"; pmf="" ;;
    *) echo "Invalid choice"; exit 1 ;;
esac

pass=""
if [ "$km" != "NONE" ]; then
    read -r -s -p "Password: " pass; echo
    if [ "${#pass}" -lt 8 ] || [ "${#pass}" -gt 63 ]; then
        echo "Password must be 8-63 characters"; exit 1
    fi
fi

read -r -p "Priority (higher is preferred) [10]: " prio
prio="${prio:-10}"
case "$prio" in ''|*[!0-9]*) echo "Priority must be a number"; exit 1 ;; esac

cp "$CONF" "$CONF.bak.$(date +%s)"

{
    echo
    echo "network={"
    echo "    ssid=\"$ssid\""
    [ "$hid" = y ] || [ "$hid" = Y ] && echo "    scan_ssid=1"
    echo "    key_mgmt=$km"
    [ -n "$pass" ] && echo "    psk=\"$pass\""
    [ -n "$pmf" ] && echo "    $pmf"
    echo "    priority=$prio"
    echo "}"
} >> "$CONF"

wpa_cli -i "$IFACE" reconfigure >/dev/null 2>&1
echo "Added '$ssid'. A backup of the old config was saved next to $CONF."
echo "Check with: wpa_cli -i $IFACE list_networks"
