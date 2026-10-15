#!/usr/bin/env bash

options=$( (seq 20 5 100; seq 110 10 200) )

chosen=$(echo "$options" | rofi -dmenu -i -p "Choose Brightness")

[ -n "$chosen" ] && hyprctl hyprsunset gamma "$chosen"
