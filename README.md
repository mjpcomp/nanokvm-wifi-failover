# nanokvm-wifi-failover

WiFi failover watchdog for the Sipeed NanoKVM Go+ (Debian 13, systemd).

`/opt/scripts/wifi.sh` only tries saved networks at start or restart, so if the preferred network disappears at runtime the device can stay offline. This watchdog checks `wpa_cli` every 15 seconds. After 4 failed checks (about 60 s without `wpa_state=COMPLETED` and an IP) it runs `/opt/scripts/wifi.sh -d restart`, which lets the saved fallback network connect.

## Install or update (one line)

Run as root on the device, over SSH or console:

    wget -qO- https://raw.githubusercontent.com/mjpcomp/nanokvm-wifi-failover/main/install.sh | bash

Or with curl:

    curl -fsSL https://raw.githubusercontent.com/mjpcomp/nanokvm-wifi-failover/main/install.sh | bash

To read the script before running it:

    wget -qO install.sh https://raw.githubusercontent.com/mjpcomp/nanokvm-wifi-failover/main/install.sh
    cat install.sh
    bash install.sh

The installer downloads everything to a temporary folder and checks each file against `SHA256SUMS`. If a download fails or a file is truncated, it stops and changes nothing. Only then does it install `wifi-watchdog.sh` and `wifi-add` in `/usr/local/bin`, install the systemd unit, and enable and restart the service.

Running it again updates an older install. If the installed version is already current, it exits. To reinstall anyway:

    wget -qO- https://raw.githubusercontent.com/mjpcomp/nanokvm-wifi-failover/main/install.sh | bash -s -- --force

The checksum protects against incomplete downloads. It does not protect against a compromised GitHub account, since the checksums come from the same repo.

## Versions

Versions use the format `YYYYMMDDNNN` (date plus a 3-digit counter for that day), for example `20261210001`.

- Installed version: `cat /usr/local/share/nanokvm-wifi-failover/VERSION`
- `wifi-add --version` prints the script version.
- The watchdog logs its version at startup: `journalctl -t wifi-watchdog --no-pager | grep version`

## Add a WiFi network

    wifi-add

It asks for the SSID, whether the network is hidden, the security type (WPA2, WPA3, WPA2/WPA3 mixed, or open), the password, and a priority. Higher priority is preferred. It backs up `/etc/wpa_supplicant.conf`, appends the network, and reloads `wpa_supplicant`. The password is stored in plain text in that file, as with any wpa_supplicant config.

## Behavior

- Waits 120 s after start before acting.
- Does nothing if WiFi is disabled (`/etc/kvm/wifi_state.conf`) or `hostapd` is running (AP mode).
- Waits 180 s after each restart attempt.
- Debug output of `wifi.sh` goes to the journal: `journalctl -t wifi-watchdog --no-pager | tail -60`.
- `KillMode=process` keeps `wpa_supplicant` and DHCP alive if the service is restarted.

## Releasing a change (maintainers)

Bump `VERSION` and the `VERSION=` line in the scripts, then regenerate the checksums in the same commit:

    sha256sum VERSION wifi-watchdog.sh wifi-watchdog.service wifi-add.sh > SHA256SUMS

Tested on one device. Firmware updates may overwrite the installed files, so reinstall afterward.
