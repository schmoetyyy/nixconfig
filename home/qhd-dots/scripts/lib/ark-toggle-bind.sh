#!/usr/bin/env bash

ASA_CLASS="steam_app_2399830"
ASE_CLASS="steam_app_346110"
BIND_CMD='2, hl.dsp.exec_cmd("/home/schmoetyyy/nixconfig/home/qhd-dots/scripts/take-all.sh")'
UNBIND_CMD='2'

SOCK="${XDG_RUNTIME_DIR:-/tmp}/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
[[ -S "$SOCK" ]] || SOCK="/tmp/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

bind_on() {
  hyprctl eval 'hl.bind("2", hl.dsp.exec_cmd("/home/schmoetyyy/nixconfig/home/qhd-dots/scripts/take-all.sh"))'
}

bind_off() {
  hyprctl eval 'hl.unbind("2")'
}

# Startzustand prüfen, falls ARK schon aktiv ist, wenn der Daemon startet
CURRENT=$(hyprctl activewindow -j | grep -o '"class": *"[^"]*"' | head -1 | cut -d'"' -f4)
if [[ "$CURRENT" == "$ASA_CLASS" || "$CURRENT" == "$ASE_CLASS" ]]; then
    bind_on
else
    bind_off
fi

# Auf Fensterwechsel reagieren
socat -U - UNIX-CONNECT:"$SOCK" | while read -r line; do
    if [[ "$line" == activewindow\>\>* ]]; then
        CLASS="${line#activewindow>>}"
        CLASS="${CLASS%%,*}"
        if [[ "$CURRENT" == "$ASA_CLASS" || "$CURRENT" == "$ASE_CLASS" ]]; then
            bind_on
        else
            bind_off
        fi
    fi
done
