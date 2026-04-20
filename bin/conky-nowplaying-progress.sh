#!/bin/bash

status="$(playerctl status 2>/dev/null)"
[ "$status" = "Playing" ] || exit 0

pos_raw="$(playerctl position 2>/dev/null)"
pos="${pos_raw%.*}"

dur_raw="$(playerctl metadata mpris:length 2>/dev/null)"
dur="${dur_raw%.*}"

BAR_LEN=20

# --- Caso radio/stream (sin duración real o absurda)
if [ -z "$dur_raw" ] || [ "$dur" -lt 1 ] || [ "$dur" -gt 86400 ]; then
    blocks=$(( (pos % BAR_LEN) + 1 ))
    bar=""
    for ((i=0;i<blocks;i++)); do bar="${bar}#"; done
    for ((i=blocks;i<BAR_LEN;i++)); do bar="${bar}-"; done
    printf "[%s]\n" "$bar"
    exit 0
fi

# Convertir microsegundos a segundos si hace falta
if [ "$dur" -gt 1000000 ]; then
    dur=$((dur / 1000000))
fi

[ "$dur" -gt 0 ] || exit 0

percent=$((100 * pos / dur))
filled=$((BAR_LEN * percent / 100))

bar=""
for ((i=0; i < BAR_LEN; i++)); do
  if [ $i -lt $filled ]; then
    bar="${bar}#"
  else
    bar="${bar}-"
  fi
done

printf "[%s] %02d:%02d / %02d:%02d\n" "$bar" \
  $((pos/60)) $((pos%60)) \
  $((dur/60)) $((dur%60))
