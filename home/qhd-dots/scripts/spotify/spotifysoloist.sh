#!/usr/bin/env bash

# Launch Spotify Soloist
PORTFILE="${XDG_RUNTIME_DIR:-/tmp}/soloist-fw-port"

fw_open()  { sudo -n /run/current-system/sw/bin/soloist-fw open "$1"; }
fw_close() { sudo -n /run/current-system/sw/bin/soloist-fw close "$1" 2>/dev/null; }

if pgrep -x soloist >/dev/null; then
  pkill -x soloist
  if [ -f "$PORTFILE" ]; then
    fw_close "$(cat "$PORTFILE")"
    rm -f "$PORTFILE"
  fi
  notify-send -u low "Soloist" "Powered off"
else
  set -a; source ~/.config/soloist/env; set +a
  setsid -f ~/.local/opt/soloist/soloist --device-name snowline \
    --api-key "$SOLOIST_API_KEY" --initial-volume 80 \
    --ws 127.0.0.1:0 >/dev/null 2>&1

  port=""
  for _ in $(seq 1 20); do
    port=$(ss -tlnp 2>/dev/null | awk '/"soloist"/ && $4 !~ /^127\./ {n=split($4,a,":"); print a[n]; exit}')
    [ -n "$port" ] && break
    sleep 0.5
  done

  if [ -n "$port" ] && fw_open "$port"; then
    echo "$port" > "$PORTFILE"
    notify-send -u low "Soloist" "Powered on"
  else
    notify-send "Soloist" "Couldnt open firewall-port"
  fi
fi
