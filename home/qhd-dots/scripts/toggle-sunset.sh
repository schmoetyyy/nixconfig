#!/usr/bin/env bash

# Enable Hyprland Sunset

if pgrep -f "hyprsunset" > /dev/null; then
    pkill hyprsunset
else
    hyprsunset -t 2700 &
fi
