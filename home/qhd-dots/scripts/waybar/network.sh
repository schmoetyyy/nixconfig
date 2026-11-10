#!/usr/bin/env bash

# Network

DIR="$(dirname "$(readlink -f "$0")")"
THEME="$HOME/.config/rofi/styles/network.rasi"

# Nerd-Font-Icons als UTF-8-Bytes
i_wifi=$'\xef\x87\xab'
i_lan=$'\xef\x83\xa8'
i_bt=$'\xef\x8a\x93'
i_vpn=$'\xef\x84\xb2'
i_nm=$'\xef\x80\x93'
i_power=$'\xef\x80\x91'

# Reihenfolge = Raster (3 Spalten, 2 Reihen)
menu() {
  printf '%s\n' "$i_power" "$i_vpn" "$i_lan" "$i_wifi" "$i_bt" "$i_nm"
}

# Status-Zeile oben
get_status() {
  local conn wifi vpn bt
  conn=$(nmcli -g connectivity general 2>/dev/null)
  wifi=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1=="yes" {print $2; exit}')
  vpn=$(nmcli -t -f NAME,TYPE connection show --active 2>/dev/null \
        | awk -F: '$2=="vpn" || $2=="wireguard" {printf "%s%s", (n++ ? ", " : ""), $1}')
  bt=$(bluetoothctl show 2>/dev/null | awk '/Powered:/ {print ($2=="yes" ? "on" : "off")}')

  local line="Wifi: ${wifi:-off}   ·   VPN: ${vpn:-off}   ·   Bluetooth: ${bt:-off}"
  [[ "$conn" != "full" ]] && line="No Internet   ·   $line"
  printf '%s' "$line"
}


idx=$(menu | rofi -dmenu -format i -no-custom \
  -p "" -mesg "$(get_status)" -theme "$THEME") || exit 0
[[ -z "$idx" ]] && exit 0

case "$idx" in
  0)  # Toggle
    if [[ "$(nmcli networking)" == "enabled" ]]; then
      nmcli networking off
      notify-send "Network" "Networking disabled"
    else
      nmcli networking on
      notify-send "Network" "Networking enabled"
    fi
    ;;
  1) "$DIR/vpn.sh" ;;
  2) "$DIR/networking.sh" ;;
  3) "$DIR/wifi.sh" ;;
  4) "$DIR/bluetooth.sh" ;;
  5) nm-connection-editor & ;;
esac
