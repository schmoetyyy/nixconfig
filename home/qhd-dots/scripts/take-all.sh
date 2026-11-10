#!/usr/bin/env bash

# ARK Take All

export YDOTOOL_SOCKET=/run/ydotoold/socket

ASA_CLASS="steam_app_2399830"
ASE_CLASS="steam_app_346110"

class=$(hyprctl activewindow -j | grep -o '"class": *"[^"]*"' | head -1 | cut -d'"' -f4)

case "$class" in
    "$ASA_CLASS")
        X1=294;  Y1=378     # Position zum Klicken
        X2=1917; Y2=268     # Endposition
        ;;
    "$ASE_CLASS")
        X1=466;  Y1=441
        X2=1759; Y2=353
        ;;
    *)
        exit 0              # kein ARK im Fokus: nichts tun
        ;;
esac

ydotool mousemove --absolute -x "$X1" -y "$Y1"
ydotool click --repeat 3 0xC0
ydotool mousemove --absolute -x "$X2" -y "$Y2"
