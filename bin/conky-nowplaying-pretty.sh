#!/bin/bash

status="$(playerctl status 2>/dev/null)"
[ "$status" = "Playing" ] || exit 0

title="$(playerctl metadata title 2>/dev/null)"
artist="$(playerctl metadata artist 2>/dev/null)"

[ -n "$artist" ] && [ -n "$title" ] \
  && line="$artist - $title" \
  || line="$(playerctl metadata xesam:title 2>/dev/null)"

[ -n "$line" ] || line="Reproduciendo…"

pos_raw="$(playerctl position 2>/dev/null)"
pos_s="${pos_raw%.*}"
[ -n "$pos_s" ] || pos_s=0

dur_raw="$(playerctl metadata mpris:length 2>/dev/null)"
dur="${dur_raw%.*}"

# Estilo moderno compatible: cuadrados rellenos y vacíos ASCII
BAR_LEN=20
FULL="■"
EMPTY="□"
LBR="["
RBR="]"

fmt_mmss() {
  printf "%02d:%02d" $(( $1 / 60 )) $(( $1 % 60 ))
}

# --- Si es radio/stream (no hay duración)
if [ -z "$dur_raw" ] || [ "$dur" -lt 1 ] || [ "$dur" -gt 86400 ]; then
  idx=$((pos_s % BAR_LEN))
  bar=""
  for ((i=0;i<BAR_LEN;i++)); do
    if [ $i -eq $idx ]; then
      bar="${bar}${FULL}"
    else
      bar="${bar}${EMPTY}"
    fi
  done
  printf "%s\n%s %s\n" "$line" "${LBR}${bar}${RBR}" "$(fmt_mmss "$pos_s")"
  exit 0
fi

# Convertir microsegundos -> segundos
if [ "$dur" -gt 1000000 ]; then
  dur=$((dur / 1000000))
fi

percent=$((100 * pos_s / dur))
filled=$((BAR_LEN * percent / 100))
(( filled < 0 )) && filled=0
(( filled > BAR_LEN )) && filled=BAR_LEN

bar=""
for ((i=0;i<BAR_LEN;i++)); do
  if [ "$i" -lt "$filled" ]; then
    bar="${bar}${FULL}"
  else
    bar="${bar}${EMPTY}"
  fi
done

printf "%s\n%s %s / %s\n" "$line" \
  "${LBR}${bar}${RBR}" \
  "$(fmt_mmss $pos_s)" "$(fmt_mmss $dur)"
