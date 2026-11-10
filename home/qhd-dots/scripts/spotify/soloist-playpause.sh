#!/usr/bin/env bash

# Soloist Toggle Play
SOLOIST=~/.local/opt/soloist/soloist

if "$SOLOIST" ctl now --json 2>/dev/null | grep -q '"status":"playing"'; then
  "$SOLOIST" ctl pause
else
  "$SOLOIST" ctl play
fi
