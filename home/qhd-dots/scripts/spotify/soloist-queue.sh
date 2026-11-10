#!/usr/bin/env bash

# Print Soloist Queue
queue=$("$HOME/.local/opt/soloist/soloist" ctl queue)
notify-send -u  "Soloist Queue" "$queue"
