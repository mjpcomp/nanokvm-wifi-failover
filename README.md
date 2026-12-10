# nanokvm-wifi-failover

WiFi failover watchdog for the Sipeed NanoKVM Go+ (Debian 13, systemd).

`/opt/scripts/wifi.sh` only tries saved networks at start or restart, so if the preferred network disappears at runtime the device can stay offline. This watchdog checks `wpa_cli` every 15 seconds. After 4 failed checks (about 60 s without `wpa_state=COMPLETED` and an IP) it runs `/opt/scripts/wifi.sh -d restart`, which lets the saved fallback network connect.

## Behavior

- Waits 120 s after start before acting.
- Does nothing if WiFi is disabled (`/etc/kvm/wifi_state.conf`) or `hostapd` is running (AP mode).
- Waits 180 s after each restart attempt.
- Debug output of `wifi.sh` is sent to the journal: `journalctl -t wifi-watchdog --no-pager | tail -60`.
- `KillMode=process` keeps `wpa_supplicant` and DHCP alive if the service is restarted.

## Install

Run as root over SSH or console, on the device:

    ./install.sh

Prioritize networks (for example a hidden SSID with `scan_ssid=1`) in `/etc/wpa_supplicant.conf` yourself. Never commit credentials.

Tested on one device; firmware updates may overwrite the installed files, so reinstall afterward.
