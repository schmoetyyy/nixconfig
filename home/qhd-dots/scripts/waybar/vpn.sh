#!/usr/bin/env bash
# hide

DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
THEME="$HOME/.config/rofi/styles/vpn.rasi"   # placeholder, see below

ICON_ON=$'\xef\x80\xa3'    # lock
ICON_OFF=$'\xef\x82\x9c'   # unlock

names=(); entries=(); active_idx=(); n_active=0

while IFS= read -r line; do
    is_active=${line##*:}; rest=${line%:*}
    type=${rest##*:};      name=${rest%:*}
    [[ $type == vpn || $type == wireguard ]] || continue
    name=${name//\\:/:}
    if [[ $is_active == yes ]]; then
        entries+=("$ICON_ON  $name (active)"); active_idx+=("${#names[@]}"); ((n_active++))
    else
        entries+=("$ICON_OFF  $name")
    fi
    names+=("$name")
done < <(nmcli -t -f NAME,TYPE,ACTIVE connection show)

if ((${#names[@]} == 0)); then
    notify-send "VPN" "No VPN connections configured"
    exit 0
fi

sel=$(printf '%s\n' "${entries[@]}" | rofi -dmenu -i -p "VPN" \
    -format i \
    -a "$(IFS=,; echo "${active_idx[*]}")" \
    -mesg "$n_active active" \
    -theme "$THEME")

[[ -z $sel ]] && exit 0
name=${names[$sel]}

if [[ " ${active_idx[*]} " == *" $sel "* ]]; then
    nmcli connection down id "$name" \
        && notify-send "VPN" "Disconnected: $name" \
        || notify-send -u critical "VPN" "Failed to disconnect: $name"
else
    nmcli connection up id "$name" \
        && notify-send "VPN" "Connected: $name" \
        || notify-send -u critical "VPN" "Failed to connect: $name"
fi
