#!/bin/bash
status="$(playerctl status 2>/dev/null)"
[ "$status" = "Playing" ] || exit 0

title="$(playerctl metadata title 2>/dev/null)"
artist="$(playerctl metadata artist 2>/dev/null)"

if [ -n "$artist" ] && [ -n "$title" ]; then
  echo "$artist - $title"
else
  line="$(playerctl metadata --format '{{title}}' 2>/dev/null)"
  [ -n "$line" ] && echo "$line" || echo "Reproduciendo…"
fi
