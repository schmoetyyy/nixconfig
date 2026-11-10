#!/usr/bin/env nix-shell
#! nix-shell -i bash -p pulseaudio jq
# Switch Audio Controller

CARD_DESC="Starship/Matisse HD Audio Controller"
A="output:iec958-stereo+input:analog-stereo"   # Digital Stereo (IEC958) + Analog Input
B="output:analog-stereo+input:analog-stereo"   # Analog Stereo Duplex

read -r CARD CURRENT < <(
  pactl -f json list cards | jq -r --arg d "$CARD_DESC" '
    .[] | select(.properties."device.description" == $d)
    | "\(.name) \(.active_profile)"'
)

if [ -z "${CARD:-}" ]; then
  echo "Karte '$CARD_DESC' nicht gefunden" >&2
  exit 1
fi

if [ "$CURRENT" = "$A" ]; then
  pactl set-card-profile "$CARD" "$B"
  echo "-> Analog Stereo Duplex"
else
  pactl set-card-profile "$CARD" "$A"
  echo "-> Digital Stereo (IEC958) + Analog Input"
fi
