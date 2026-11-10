#!/usr/bin/env bash

# Toggle Bluetooth

MAC_RE='([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}'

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

while true; do
    MENU=""

    if bt_powered; then
        MENU+="󰂯  Deactivate Bluetooth"$'\n'
        MENU+="󰂃  Open Blueman"$'\n'
        MENU+="󰔄  Rescan for devices"$'\n'

        PAIRED=$(bluetoothctl devices Paired)
        CONNECTED=$(bluetoothctl devices Connected)
        ALL=$(bluetoothctl devices)

        if [ -n "$PAIRED" ]; then
            MENU+="--- Known Devices ---"$'\n'
            while read -r _ mac name; do
                [ -z "$mac" ] && continue
                if grep -qi "$mac" <<< "$CONNECTED"; then
                    MENU+="󰂱  $name (active) |$mac"$'\n'
                else
                    MENU+="󰂲  $name |$mac"$'\n'
                fi
            done <<< "$PAIRED"
        fi

        UNKNOWN=""
        while read -r _ mac name; do
            [ -z "$mac" ] && continue
            grep -qi "$mac" <<< "$PAIRED" && continue
            UNKNOWN+="󰂲  $name |$mac"$'\n'
        done <<< "$ALL"

        if [ -n "$UNKNOWN" ]; then
            MENU+="--- Unknown Devices ---"$'\n'
            MENU+="$UNKNOWN"
        fi
    else
        MENU+="󰂯  Activate Bluetooth"$'\n'
        MENU+="󰂃  Open Blueman"$'\n'
    fi

    SELECTED=$(printf '%s' "$MENU" | rofi -dmenu -i -p "Bluetooth:")
    [ -z "$SELECTED" ] && exit 0

    MAC=$(grep -oE "$MAC_RE" <<< "$SELECTED" | head -n1)

    case "$SELECTED" in
        *"Rescan for devices"*)
            do_scan
            continue
            ;;
        *"Deactivate Bluetooth"*)
            if bt_off; then
                notify-send "Bluetooth" "deactivated"
            else
                notify-send "Bluetooth" "could not deactivate"
            fi
            exit 0
            ;;
        *"Activate Bluetooth"*)
            rfkill unblock bluetooth
            bluetoothctl power on
            notify-send "Bluetooth" "enabled"
            sleep 1
            start_librepods
            continue
            ;;
        *"Open Blueman"*)
            blueman-manager &
            exit 0
            ;;
        "---"*)
            continue
            ;;
    esac

    if [ -n "$MAC" ]; then
        NAME=$(sed -E 's/^[^ ]+  //; s/ \(active\)//; s/ \|.*//' <<< "$SELECTED")
        INFO=$(bluetoothctl info "$MAC")
        IS_PAIRED=$(awk '/Paired:/ {print $2}' <<< "$INFO")
        IS_CONNECTED=$(awk '/Connected:/ {print $2}' <<< "$INFO")

        if [ "$IS_PAIRED" = "no" ]; then
            notify-send "Bluetooth" "pairing $NAME..."
            bluetoothctl pair "$MAC"
            bluetoothctl trust "$MAC"
            bluetoothctl connect "$MAC"
        elif [ "$IS_CONNECTED" = "yes" ]; then
            notify-send "Bluetooth" "disconnecting $NAME..."
            bluetoothctl disconnect "$MAC"
        else
            notify-send "Bluetooth" "connecting $NAME..."
            bluetoothctl connect "$MAC"
        fi

        exit 0
    fi
done
