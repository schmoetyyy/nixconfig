#!/usr/bin/env bash

# Wifi script

source "$(dirname "$(readlink -f "$0")")/../lib/_roficommon.sh"

I_BACK=$'\xef\x81\xa0'
I_SCAN=$'\xef\x80\xa1'
I_POWER=$'\xef\x80\x91'
I_LOCK=$'\xef\x80\xa3'
I_WIFI=$'\xef\x87\xab'

items=(); kind=(); ssid_of=(); sec_of=(); active=""; current=""

add() { items+=("$1"); kind+=("$2"); ssid_of+=("${3:-}"); sec_of+=("${4:-}"); }

build() {
    items=(); kind=(); ssid_of=(); sec_of=(); active=""; current=""
    add "$I_BACK  Back" back

    if [[ $(nmcli radio wifi) == enabled ]]; then
        add "$I_POWER  Turn Wifi off" off
        add "$I_SCAN  Rescan" scan

        local -A seen=()
        local inuse signal sec ssid label
        while IFS=: read -r inuse signal sec ssid; do
            ssid=${ssid//\\:/:}
            [[ -z $ssid || -n ${seen[$ssid]:-} ]] && continue
            seen[$ssid]=1
            if [[ -n $sec ]]; then lock="$I_LOCK"; else lock=" "; fi
            printf -v label '%s  %-26s %3s%%  %s' "$I_WIFI" "$ssid" "$signal" "$lock"
            add "$label" net "$ssid" "$sec"
            if [[ $inuse == "*" ]]; then
                active+="${active:+,}$(( ${#items[@]} - 1 ))"
                current=$ssid
            fi
        done < <(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list | sort -t: -k1,1r -k2,2nr)
    else
        add "$I_POWER  Turn Wifi on" on
    fi
}

connect() {
    local ssid=$1 sec=$2 pw out
    if nmcli -t -f NAME connection show | grep -Fxq -- "${ssid//:/\\:}"; then
        out=$(nmcli connection up id "$ssid" 2>&1)
    elif [[ -n $sec ]]; then
        pw=$(rofi_password "Password: $ssid") || return 0
        [[ -z $pw ]] && return 0
        out=$(nmcli dev wifi connect "$ssid" password "$pw" 2>&1)
    else
        out=$(nmcli dev wifi connect "$ssid" 2>&1)
    fi
    if [[ $? -eq 0 ]]; then notify "Wifi connected" "$ssid"; else notify "Wifi failed" "$out"; fi
}

while true; do
    build
    args=(-p "WiFi" -mesg "${current:+Connected: $current}${current:-Not connected}")
    [[ -n $active ]] && args+=(-a "$active")

    idx=$(printf '%s\n' "${items[@]}" | rofi_list "${args[@]}") || exit 0

    case ${kind[$idx]} in
        back) back ;;
        off)  nmcli radio wifi off; sleep 1 ;;
        on)   nmcli radio wifi on;  sleep 2 ;;
        scan) nmcli dev wifi rescan 2>/dev/null; sleep 2 ;;
        net)
            if [[ ${ssid_of[$idx]} == "$current" ]]; then
                nmcli connection down id "$current" >/dev/null 2>&1 && notify "Wifi disconnected" "$current"
            else
                connect "${ssid_of[$idx]}" "${sec_of[$idx]}"
            fi
            ;;
    esac
done
