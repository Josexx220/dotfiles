#!/bin/bash

# Crea el directorio si no existe
mkdir -p ~/.cache/conky

# Cuenta paquetes upgradable ignorando header
COUNT=$(apt list --upgradable 2>/dev/null | tail -n +2 | wc -l)

# Guarda el número
echo "$COUNT" > ~/.cache/conky/updates.txt

# Para debug (opcional, puedes comentarlo después)
# echo "Paquetes encontrados: $COUNT"
