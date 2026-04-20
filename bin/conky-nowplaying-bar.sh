#!/bin/bash
status="$(playerctl status 2>/dev/null)"
[ "$status" = "Playing" ] || exit 0

pos_raw="$(playerctl position 2>/dev/null)"
pos_s="${pos_raw%.*}"
[ -n "$pos_s" ] || pos_s=0

dur_raw="$(playerctl metadata mpris:length 2>/dev/null)"
dur="${dur_raw%.*}"

BAR_LEN=18
FULL="▰"
EMPTY="▱"
LBR="["
RBR="]"

fmt_mmss() { printf "%02d:%02d" $(( $1 / 60 )) $(( $1 % 60 )); }

# Si no hay duración (radio/stream): barra “corriendo”
if [ -z "$dur_raw" ] || [ "$dur" -lt 1 ] || [ "$dur" -gt 86400 ]; then
  idx=$((pos_s % BAR_LEN))
  bar=""
  for ((i=0;i<BAR_LEN;i++)); do
    if [ "$i" -eq "$idx" ]; then
      bar="${bar}▰"
    else
      bar="${bar}${EMPTY}"
    fi
  done
  printf "%s %s\n" "${LBR}${bar}${RBR}" "$(fmt_mmss "$pos_s")"
  exit 0
fi

# Convert microsegundos -> segundos si viniera enorme
if [ "$dur" -gt 1000000 ]; then
  dur=$((dur / 1000000))
fi
[ "$dur" -gt 0 ] || exit 0

percent=$((100 * pos_s / dur))
filled=$((BAR_LEN * percent / 100))
[ "$filled" -lt 0 ] && filled=0
[ "$filled" -gt "$BAR_LEN" ] && filled="$BAR_LEN"

bar=""
for ((i=0;i<BAR_LEN;i++)); do
  if [ "$i" -lt "$filled" ]; then
    bar="${bar}${FULL}"
  else
    bar="${bar}${EMPTY}"
  fi
done

printf "%s %s / %s\n" "${LBR}${bar}${RBR}" "$(fmt_mmss "$pos_s")" "$(fmt_mmss "$dur")"
