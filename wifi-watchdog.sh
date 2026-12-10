#!/usr/bin/env bash
VERSION=20261210001
IFACE=wlan0
CHECK=15
FAILS_MAX=4
COOLDOWN=180
BOOT_GRACE=120

logger -t wifi-watchdog "version $VERSION started"
sleep "$BOOT_GRACE"
fails=0
while true; do
    sleep "$CHECK"
    grep -q '^WIFI_ENABLED=1' /etc/kvm/wifi_state.conf 2>/dev/null || { fails=0; continue; }
    pgrep -x hostapd >/dev/null && { fails=0; continue; }
    st=$(wpa_cli -i "$IFACE" status 2>/dev/null)
    if grep -q '^wpa_state=COMPLETED' <<<"$st" && grep -q '^ip_address=' <<<"$st"; then
        fails=0
        continue
    fi
    fails=$((fails + 1))
    if [ "$fails" -ge "$FAILS_MAX" ]; then
        logger -t wifi-watchdog "no WiFi for $((fails * CHECK))s, running wifi.sh restart"
        /opt/scripts/wifi.sh -d restart >/run/wifi-watchdog.last 2>&1
        logger -t wifi-watchdog -f /run/wifi-watchdog.last
        fails=0
        sleep "$COOLDOWN"
    fi
done
