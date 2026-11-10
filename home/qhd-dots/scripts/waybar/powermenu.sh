#!/usr/bin/env bash

# Power Menu

# Current Theme
dir="$HOME/.config/rofi/styles/"
theme='powermenu'

TIMED_SHUTDOWN_SCRIPT="$HOME/nixconfig/home/qhd-dots/scripts/waybar/timed-shutdown.sh"

# CMDs
uptime="$(awk '{
  s = int($1); d = int(s/86400); h = int((s%86400)/3600); m = int((s%3600)/60);
  out = "";
  if (d > 0) out = out d "d ";
  if (h > 0) out = out h "h ";
  print out m "min"
}' /proc/uptime)"
host=`hostname`

# Options (Nerd-Font-Icons als UTF-8-Bytes)
shutdown=$'\xef\x80\x91'   # nf-fa-power_off
reboot=$'\xef\x80\xa1'     # nf-fa-refresh
hybrid=$'\xef\x86\x86'     # nf-fa-moon_o
logout=$'\xef\x82\x8b'     # nf-fa-sign_out
timed=$'\xef\x80\x97'      # nf-fa-clock_o
cancel=$'\xef\x81\x9e'     # nf-fa-ban
yes=$'\xef\x80\x8c'        # nf-fa-check
no=$'\xef\x80\x8d'         # nf-fa-times

# Rofi CMD
rofi_cmd() {
	rofi -dmenu \
		-p " $USER@$host" \
		-mesg " Uptime: $uptime" \
		-theme ${dir}/${theme}.rasi
}

# Confirmation CMD
confirm_cmd() {
	rofi -theme-str 'window {location: center; anchor: center; fullscreen: false; width: 350px;}' \
		-theme-str 'mainbox {orientation: vertical; children: [ "message", "listview" ];}' \
		-theme-str 'listview {columns: 2; lines: 1;}' \
		-theme-str 'element-text {horizontal-align: 0.5;}' \
		-theme-str 'textbox {horizontal-align: 0.5;}' \
		-dmenu \
		-p 'Confirmation' \
		-mesg 'Are you Sure?' \
		-theme ${dir}/${theme}.rasi
}

# Ask for confirmation
confirm_exit() {
	echo -e "$yes\n$no" | confirm_cmd
}

# Pass variables to rofi dmenu
run_rofi() {
	echo -e "$shutdown\n$hybrid\n$timed\n$reboot\n$logout\n$cancel" | rofi_cmd
}

# Execute Command
run_cmd() {
	selected="$(confirm_exit)"
	if [[ "$selected" == "$yes" ]]; then
		case "$1" in
			--shutdown)
				systemctl poweroff
				;;
			--reboot)
				systemctl reboot
				;;
			--hybrid)
				playerctl pause 2>/dev/null || true
				systemctl hybrid-sleep
				;;
			--logout)
				hyprctl dispatch exit
				;;
		esac
	else
		exit 0
	fi
}

# Geplantes Herunterfahren abbrechen
cancel_shutdown() {
	# Nur abbrechen, wenn wirklich ein Shutdown geplant ist
	if [[ "$(shutdown --show 2>&1)" =~ [0-9]{2}:[0-9]{2}:[0-9]{2} ]]; then
		shutdown -c
		notify-send -u low "Power" "Cancelled planned shutdown"
	else
		notify-send -u low "Power" "Couldn't find planned shutdown"
	fi
}

# Actions
chosen="$(run_rofi)"
case ${chosen} in
    $shutdown)
		run_cmd --shutdown
        ;;
    $reboot)
		run_cmd --reboot
        ;;
    $hybrid)
		run_cmd --hybrid
        ;;
    $logout)
		run_cmd --logout
        ;;
    $timed)
		"$TIMED_SHUTDOWN_SCRIPT"
        ;;
    $cancel)
		cancel_shutdown
        ;;
esac
