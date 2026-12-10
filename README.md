# nanokvm-wifi-failover

WiFi failover watchdog for the Sipeed NanoKVM Go+ (Debian 13, systemd).

`/opt/scripts/wifi.sh` only tries saved networks at start or restart, so if the preferred network disappears at runtime the device can stay offline. This watchdog checks `wpa_cli` every 15 seconds. After 4 failed checks (about 60 s without `wpa_state=COMPLETED` and an IP) it runs `/opt/scripts/wifi.sh -d restart`, which lets the saved fallback network connect.

## Install (one line)

Run as root on the device, over SSH or console:

    wget -qO- https://raw.githubusercontent.com/mjpcomp/nanokvm-wifi-failover/main/install.sh | bash

Or with curl:

    curl -fsSL https://raw.githubusercontent.com/mjpcomp/nanokvm-wifi-failover/main/install.sh | bash

To read the script before running it:

    wget -qO install.sh https://raw.githubusercontent.com/mjpcomp/nanokvm-wifi-failover/main/install.sh
    cat install.sh
    bash install.sh

The installer puts `wifi-watchdog.sh` and `wifi-add` in `/usr/local/bin`, installs the systemd unit, and enables and starts the service. Run it again to update.

## Add a WiFi network

    wifi-add

It asks for the SSID, whether the network is hidden, the security type (WPA2, WPA3, WPA2/WPA3 mixed, or open), the password, and a priority. Higher priority is preferred. It backs up `/etc/wpa_supplicant.conf`, appends the network, and reloads `wpa_supplicant`. The password is stored in plain text in that file, as with any wpa_supplicant config.

## Behavior

- Waits 120 s after start before acting.
- Does nothing if WiFi is disabled (`/etc/kvm/wifi_state.conf`) or `hostapd` is running (AP mode).
- Waits 180 s after each restart attempt.
- Debug output of `wifi.sh` goes to the journal: `journalctl -t wifi-watchdog --no-pager | tail -60`.
- `KillMode=process` keeps `wpa_supplicant` and DHCP alive if the service is restarted.

Tested on one device. Firmware updates may overwrite the installed files, so reinstall afterward.
