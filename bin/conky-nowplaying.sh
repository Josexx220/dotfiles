#!/bin/bash
# Muestra "Artista - Título" solo si hay un player reproduciendo
status="$(playerctl status 2>/dev/null)"
[ "$status" = "Playing" ] || exit 0

artist="$(playerctl metadata artist 2>/dev/null)"
title="$(playerctl metadata title 2>/dev/null)"

# si no hay artista, igual mostramos título
if [ -n "$artist" ]; then
  echo "$artist - $title"
else
  echo "$title"
fi
