#!/usr/bin/env bash

if [ "$(bluetoothctl show | awk '/Powered:/ {print $2}')" = "yes" ]; then
    setsid -f librepods > /dev/null 2>&1
fi
