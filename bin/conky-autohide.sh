#!/usr/bin/env bash

# Muestra Conky SOLO cuando el workspace actual no tiene ventanas "reales".
# Requiere: i3-msg, jq

while true; do
  # Obtiene el workspace enfocado
  ws=$(i3-msg -t get_workspaces | jq -r '.[] | select(.focused==true).name')

  # Cuenta ventanas en ese workspace (nodes con window != null)
  count=$(i3-msg -t get_tree | jq --arg ws "$ws" '
    def wsnode:
      recurse(.nodes[]?, .floating_nodes[]?) | select(.type=="workspace" and .name==$ws);
    wsnode
    | [recurse(.nodes[]?, .floating_nodes[]?) | select(.window? != null)] | length
  ')

  if [ "$count" -eq 0 ]; then
    # No hay ventanas -> mostrar Conky
    pgrep -x conky >/dev/null || conky -c ~/.config/conky/conky.conf >/dev/null 2>&1 &
  else
    # Hay ventanas -> ocultar Conky
    pkill -x conky >/dev/null 2>&1
  fi

  sleep 1
done

