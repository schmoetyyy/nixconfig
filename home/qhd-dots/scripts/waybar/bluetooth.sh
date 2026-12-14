#!/usr/bin/env bash

# Toggle Bluetooth

DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
THEME="$HOME/.config/rofi/styles/bluetooth.rasi"

# Nerd-Font-Icons
I_BACK=$'\xef\x81\xa0'
I_SCAN=$'\xef\x80\xa1'
I_POWER=$'\xef\x80\x91'
I_BLUEMAN=$'\xef\x80\x93'

start_librepods() {
    pgrep -f librepods > /dev/null && return
    setsid -f librepods > /dev/null 2>&1
}

stop_librepods() {
    pkill -f librepods 2> /dev/null
}

do_scan() {
    notify-send "Bluetooth" "Searching for devices in area..." -t 3000
    bluetoothctl --timeout 8 scan on > /dev/null 2>&1
}

bt_powered() {
    [ "$(bluetoothctl show | awk '/Powered:/ {print $2}')" = "yes" ]
}
bt_off() {
    stop_librepods
    bluetoothctl scan off > /dev/null 2>&1
    for dev in $(bluetoothctl devices Connected | awk '{print $2}'); do
        bluetoothctl disconnect "$dev" > /dev/null 2>&1
    done
    for _ in 1 2 3 4 5; do
        bluetoothctl power off > /dev/null 2>&1
        sleep 0.5
        bt_powered || return 0
    done
    return 1
}

markup() {
    local s=${1//&/"&amp;"}
    s=${s//</"&lt;"}
    printf '%s' "${s//>/"&gt;"}"
}

device_icon() {
    case $1 in
        audio-head*)       printf '󰋋' ;;
        audio-*)           printf '󰓃' ;;
        input-mouse)       printf '󰍽' ;;
        input-keyboard)    printf '󰌌' ;;
        input-gaming)      printf '󰊴' ;;
        phone)             printf '󰄜' ;;
        computer)          printf '󰌢' ;;
        *)                 printf '󰂯' ;;
    esac
}

# items: Text der Zeile, kind: Aktion, mac/name: nur bei Geräten
add() { items+=("$1"); kind+=("$2"); mac_of+=("${3:-}"); name_of+=("${4:-}"); }

add_header() {
    add "<span size='small' weight='bold' foreground='#a89984'>$1</span>" header
}

add_device() { # mac name icon connected battery
    local label short=$2
    (( ${#short} > 26 )) && short="${short:0:25}…"
    printf -v label '%s  %-26s' "$(device_icon "$3")" "$short"
    label=$(markup "$label")
    [[ -n $5 ]] && label+=" $(printf '%3s%%' "$5")"
    [[ $4 == yes ]] && active+="${active:+,}${#items[@]}"
    add "$label" device "$1" "$2"
}

build() {
    items=(); kind=(); mac_of=(); name_of=(); active=""; first=""
    status="Bluetooth is off"

    add "$I_BACK  Back" back

    if ! bt_powered; then
        add "$I_POWER  Turn Bluetooth on" on
        add "$I_BLUEMAN  Open Blueman" blueman
        return
    fi

    first=2   # ohne Geräte: Rescan vorausgewählt
    add "$I_POWER  Turn Bluetooth off" off
    add "$I_SCAN  Rescan" scan
    add "$I_BLUEMAN  Open Blueman" blueman

    local paired mac name info connected icon battery summary=""
    paired=$(bluetoothctl devices Paired)

    if [[ -n $paired ]]; then
        add_header "KNOWN DEVICES"
        first=${#items[@]}
        while read -r _ mac name; do
            [[ -z $mac ]] && continue
            info=$(bluetoothctl info "$mac" < /dev/null)
            connected=$(awk '/Connected:/ {print $2}' <<< "$info")
            icon=$(awk '/Icon:/ {print $2}' <<< "$info")
            battery=""
            if [[ $connected == yes ]]; then
                battery=$(sed -nE 's/.*Battery Percentage:.*\(([0-9]+)\).*/\1/p' <<< "$info")
                summary+=$'\n'"$(markup "$name")"
            fi
            add_device "$mac" "$name" "$icon" "$connected" "$battery"
        done <<< "$paired"
    fi

    local header_done=""
    while read -r _ mac name; do
        [[ -z $mac ]] && continue
        grep -qi "$mac" <<< "$paired" && continue
        [[ -z $header_done ]] && { add_header "NEW DEVICES"; header_done=1; }
        add_device "$mac" "$name" "" no ""
    done < <(bluetoothctl devices)

    if [[ -n $summary ]]; then
        status="<span foreground='#fabd2f'><b>Connected</b></span>$summary"
    else
        status="Not connected"
    fi
}

# Überschriften sind nicht auswählbar
rows() {
    local i
    for i in "${!items[@]}"; do
        if [[ ${kind[$i]} == header ]]; then
            printf '%s\0nonselectable\x1ftrue\n' "${items[$i]}"
        else
            printf '%s\n' "${items[$i]}"
        fi
    done
}

toggle_device() {
    local mac=$1 name=$2 info verb ok
    info=$(bluetoothctl info "$mac")

    if [[ $(awk '/Paired:/ {print $2}' <<< "$info") == no ]]; then
        notify-send "Bluetooth" "pairing $name..."
        bluetoothctl pair "$mac" && bluetoothctl trust "$mac" && bluetoothctl connect "$mac"
        ok=$? verb="pair with"
    elif [[ $(awk '/Connected:/ {print $2}' <<< "$info") == yes ]]; then
        notify-send "Bluetooth" "disconnecting $name..."
        bluetoothctl disconnect "$mac"
        ok=$? verb="disconnect"
    else
        notify-send "Bluetooth" "connecting $name..."
        bluetoothctl connect "$mac"
        ok=$? verb="connect to"
    fi

    (( ok == 0 )) || notify-send -u critical "Bluetooth" "could not $verb $name"
}

while true; do
    build

    args=(-p "󰂯" -mesg "$status" -selected-row "$first")
    [[ -n $active ]] && args+=(-a "$active")

    idx=$(rows | rofi -dmenu -i -no-custom -markup-rows -format i \
        -theme "$THEME" "${args[@]}") || exit 0
    [[ -z $idx ]] && exit 0

    case ${kind[$idx]} in
        back)
            exec "$DIR/network.sh"
            ;;
        scan)
            do_scan
            ;;
        off)
            if bt_off; then
                notify-send "Bluetooth" "deactivated"
            else
                notify-send "Bluetooth" "could not deactivate"
            fi
            exit 0
            ;;
        on)
            rfkill unblock bluetooth
            bluetoothctl power on
            notify-send "Bluetooth" "enabled"
            sleep 1
            start_librepods
            ;;
        blueman)
            blueman-manager &
            exit 0
            ;;
        device)
            toggle_device "${mac_of[$idx]}" "${name_of[$idx]}"
            exit 0
            ;;
    esac
done
