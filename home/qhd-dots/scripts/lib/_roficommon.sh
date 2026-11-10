#!/usr/bin/env bash

# hide

# Gemeinsame Helfer für die Network-Menüs (per "source" laden)

DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
THEME="$HOME/.config/rofi/styles/network.rasi"

# Liste (1 Spalte) im gleichen Stil. Gibt den Index zurück, Abbruch = Exit 1.
# Nutzung: idx=$(printf '%s\n' "${items[@]}" | rofi_list -p "WiFi" -mesg "Text" [-a 2]) || exit 0
rofi_list() {
    rofi -dmenu -i -no-custom -format i \
        -theme "$THEME" \
        -theme-str 'listview { columns: 1; lines: 8; }' \
        "$@"
}

# Passwort-Eingabe, gibt Text auf stdout aus
rofi_password() {
    rofi -dmenu -password -theme "$THEME" \
        -theme-str 'listview { enabled: false; }' \
        -p "${1:-Password}" < /dev/null
}

notify() { notify-send -a network "$1" "${2:-}"; }

# Zurück ins Hauptmenü
back() { exec "$DIR/network.sh"; }
