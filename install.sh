#!/usr/bin/env bash
set -e
install -m 755 wifi-watchdog.sh /usr/local/bin/wifi-watchdog.sh
install -m 644 wifi-watchdog.service /etc/systemd/system/wifi-watchdog.service
systemctl daemon-reload
systemctl enable --now wifi-watchdog
