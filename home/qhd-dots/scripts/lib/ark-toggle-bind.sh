#!/usr/bin/env bash

#hide

ASA_CLASS="steam_app_2399830"
ASE_CLASS="steam_app_346110"
TAKE_ALL="/home/schmoetyyy/nixconfig/home/qhd-dots/scripts/take-all.sh"

SOCK="${XDG_RUNTIME_DIR:-/tmp}/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
[[ -S "$SOCK" ]] || SOCK="/tmp/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

STATE="off"   # merkt sich den aktuellen Zustand, damit nur bei Änderung umgeschaltet wird

is_ark() {
    [[ "$1" == "$ASA_CLASS" || "$1" == "$ASE_CLASS" ]]
}

bind_on() {
    hyprctl eval 'hl.unbind("2")' >/dev/null 2>&1
    hyprctl eval "hl.bind(\"2\", hl.dsp.exec_cmd(\"$TAKE_ALL\"))" >/dev/null 2>&1
    STATE="on"
}

bind_off() {
    hyprctl eval 'hl.unbind("2")' >/dev/null 2>&1
    STATE="off"
}

update() {
    if is_ark "$1"; then
        [[ "$STATE" == "on" ]] || bind_on
    else
        [[ "$STATE" == "off" ]] || bind_off
    fi
}

# Startzustand prüfen, falls ARK schon aktiv ist, wenn der Daemon startet
CURRENT=$(hyprctl activewindow -j | grep -o '"class": *"[^"]*"' | head -1 | cut -d'"' -f4)
if is_ark "$CURRENT"; then
    bind_on
else
    bind_off
fi

# Auf Fensterwechsel reagieren (ohne Pipe, damit STATE im Hauptprozess bleibt)
while read -r line; do
    if [[ "$line" == activewindow\>\>* ]]; then
        CLASS="${line#activewindow>>}"
        CLASS="${CLASS%%,*}"
        update "$CLASS"
    fi
done < <(socat -U - UNIX-CONNECT:"$SOCK")
