#!/usr/bin/env bash

# hide
# Script-Launcher

DIR="$HOME/nixconfig/home/qhd-dots/scripts"
THEME="$HOME/.config/rofi/styles/script-launcher.rasi"
SELF="$(basename "$0")"

declare -A map
entries=""

while IFS= read -r -d '' f; do
  name=$(basename "$f")
  [[ "$name" == "$SELF" ]] && continue

  line=$(sed -n '3p' "$f" | tr -d '\r')

  # Alias nur, wenn Zeile 3 mit # beginnt
  alias=""
  [[ "$line" == \#* ]] && alias=$(sed 's/^#[[:space:]]*//' <<< "$line")

  # "hide" (egal ob #hide oder # hide, groß/klein) -> überspringen
  [[ "${alias,,}" == "hide" ]] && continue

  label="${alias:-$name}"
  map["$label"]="$f"
  entries+="$label"$'\n'
done < <(find -L "$DIR" -type f -executable -print0 | sort -z)

choice=$(printf '%s' "$entries" | rofi -dmenu -i -no-custom -p "Scripts" -theme "$THEME")
[[ -n "$choice" && -n "${map[$choice]}" ]] && "${map[$choice]}" &
