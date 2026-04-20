#!/bin/bash

opcion="$(printf "Bloquear\nReiniciar\nApagar\nCerrar sesión" | rofi -dmenu -i -p "Power:" -theme ~/.config/rofi/power.rasi)"

case "$opcion" in
    "Bloquear")
        i3lock
        ;;
    "Reiniciar")
        loginctl reboot
        ;;
    "Apagar")
        loginctl poweroff
        ;;
    "Cerrar sesión")
        i3-msg exit
        ;;
esac
