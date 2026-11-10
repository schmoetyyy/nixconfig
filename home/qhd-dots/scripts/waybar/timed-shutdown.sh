#!/usr/bin/env bash

# Timed Shutdown
# Timed Shutdown: Minuten eintippen, Enter

THEME="$HOME/.config/rofi/styles/timed.rasi"

# Hinweis, falls schon ein Shutdown geplant ist
# Hinweis, falls schon ein Shutdown geplant ist
status="$(shutdown --show 2>&1 | head -n1)"
if [[ "$status" =~ ([0-9]{2}:[0-9]{2}:[0-9]{2}) ]]; then
  status="Shutdown scheduled for ${BASH_REMATCH[1]}"
else
  status="No shutdown scheduled"
fi

input=$(rofi -dmenu -format f \
  -p "Shutdown in (Min):" \
  -mesg "$status" \
  -theme "$THEME") || exit 0

# Nur ganze Zahlen größer 0 erlauben
if ! [[ "$input" =~ ^[0-9]+$ ]] || (( 10#$input == 0 )); then
  notify-send -u low"Timed Shutdown" "Invalid format: '$input'"
  exit 1
fi

minutes=$(( 10#$input ))

# Vorhandenen Timer ersetzen
shutdown -c 2>/dev/null

shutdown -P "+$minutes"
notify-send "Timed Shutdown" "Shutting down at $(date -d "+$minutes minutes" +%H:%M)"
