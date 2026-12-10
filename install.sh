#!/usr/bin/env bash
BASE=https://raw.githubusercontent.com/mjpcomp/nanokvm-wifi-failover/main
VDIR=/usr/local/share/nanokvm-wifi-failover

main() {
    set -e
    force=0
    [ "$1" = "--force" ] && force=1
    [ "$(id -u)" = 0 ] || { echo "Run as root"; exit 1; }
    command -v sha256sum >/dev/null 2>&1 || { echo "sha256sum not found"; exit 1; }

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT

    fetch() {
        if command -v wget >/dev/null 2>&1; then wget -qO "$2" "$BASE/$1"
        else curl -fsSL -o "$2" "$BASE/$1"; fi
    }

    for f in SHA256SUMS VERSION wifi-watchdog.sh wifi-watchdog.service wifi-add.sh; do
        fetch "$f" "$tmp/$f" || { echo "Download failed: $f. Nothing was changed."; exit 1; }
    done

    (cd "$tmp" && sha256sum -c SHA256SUMS >/dev/null 2>&1) || {
        echo "Checksum verification failed. Nothing was changed. Try again in a few minutes."
        exit 1
    }

    new=$(tr -d '[:space:]' < "$tmp/VERSION")
    old=""
    [ -r "$VDIR/VERSION" ] && old=$(tr -d '[:space:]' < "$VDIR/VERSION")
    case "$new" in ''|*[!0-9]*) echo "Bad version in download"; exit 1 ;; esac
    case "$old" in *[!0-9]*) old="" ;; esac

    if [ -n "$old" ] && [ "$old" -ge "$new" ] && [ "$force" = 0 ]; then
        echo "Already up to date (installed $old, available $new). Use --force to reinstall."
        exit 0
    fi
    if [ -n "$old" ]; then echo "Updating $old -> $new"; else echo "Installing $new"; fi

    install -m 755 "$tmp/wifi-watchdog.sh" /usr/local/bin/wifi-watchdog.sh
    install -m 755 "$tmp/wifi-add.sh" /usr/local/bin/wifi-add
    install -m 644 "$tmp/wifi-watchdog.service" /etc/systemd/system/wifi-watchdog.service
    mkdir -p "$VDIR"
    install -m 644 "$tmp/VERSION" "$VDIR/VERSION"

    systemctl daemon-reload
    systemctl enable wifi-watchdog
    systemctl restart wifi-watchdog
    echo "Installed version $new. Watchdog is active. Run 'wifi-add' to add a WiFi network."
}

main "$@"
