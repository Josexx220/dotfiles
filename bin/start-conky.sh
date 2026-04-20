#!/bin/sh
sleep 2
killall conky 2>/dev/null
conky -c "$HOME/.config/conky/conky.conf" >/dev/null 2>&1 &
