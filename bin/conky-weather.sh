#!/bin/bash
# Clima para Conky (San Juan) con icono + descripción en español (Open-Meteo)

URL="https://api.open-meteo.com/v1/forecast?latitude=-31.5375&longitude=-68.5364&current=temperature_2m,weather_code&timezone=America/Argentina/San_Juan"

json="$(curl -fsS --max-time 5 "$URL" 2>/dev/null)" || { echo "--"; exit 0; }

temp="$(echo "$json" | sed -n 's/.*"temperature_2m":\([0-9.]\+\).*/\1/p')"
code="$(echo "$json" | sed -n 's/.*"weather_code":\([0-9]\+\).*/\1/p')"

[ -n "$temp" ] && [ -n "$code" ] || { echo "--"; exit 0; }

# Mapeo WMO weather_code -> texto + icono (simple y útil)
icon="🌡️"
desc="Clima"

case "$code" in
  0) icon="☀️"; desc="Despejado" ;;
  1|2) icon="🌤️"; desc="Poco nublado" ;;
  3) icon="☁️"; desc="Nublado" ;;
  45|48) icon="🌫️"; desc="Niebla" ;;
  51|53|55) icon="🌦️"; desc="Llovizna" ;;
  56|57) icon="🌧️"; desc="Llovizna helada" ;;
  61|63|65) icon="🌧️"; desc="Lluvia" ;;
  66|67) icon="🌧️"; desc="Lluvia helada" ;;
  71|73|75) icon="❄️"; desc="Nieve" ;;
  77) icon="❄️"; desc="Nieve granulada" ;;
  80|81|82) icon="🌧️"; desc="Chubascos" ;;
  85|86) icon="❄️"; desc="Chubascos de nieve" ;;
  95) icon="⛈️"; desc="Tormenta" ;;
  96|99) icon="⛈️"; desc="Tormenta fuerte" ;;
  *) icon="🌡️"; desc="Clima" ;;
esac

# Redondeo simple (sin dependencias): si es 26.3 -> 26°C
t="${temp%.*}"

echo "$icon $desc ${t}°C"
