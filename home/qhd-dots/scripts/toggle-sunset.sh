#!/usr/bin/env bash

if pgrep -f "hyprsunset" > /dev/null; then
    pkill hyprsunset
else
    hyprsunset -t 2700 &
fi
