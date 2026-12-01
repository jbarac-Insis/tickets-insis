#!/usr/bin/env bash
# NO es un hook: lo ejecuta el coordinador al arrancar un PEDIDO NUEVO (un cambio nuevo).
#
#   reset.sh <nombre-del-cambio>
#
# El estado del workflow se deriva del log, y el log es de UN solo cambio. Si no se lo
# aparta, las aprobaciones del cambio anterior quedarían valiendo para el nuevo.
# Por eso el log viejo se guarda en .sdd/history/ y se arranca uno limpio.
source "$(dirname "$0")/lib.sh"

name="${1:?Uso: reset.sh <nombre-del-cambio>}"

if [ -s "$LOG_FILE" ]; then
  prev=$(awk -F' [|] ' '$2 ~ /^NEW/ { n = $3; gsub(/ +$/, "", n) } END { print n }' "$LOG_FILE")
  mkdir -p "$PROJECT_DIR/.sdd/history"
  dest="$PROJECT_DIR/.sdd/history/$(date -u +%Y%m%dT%H%M%SZ)-${prev:-sin-nombre}.log"
  mv "$LOG_FILE" "$dest"
  echo "↪ log anterior guardado en ${dest#"$PROJECT_DIR"/}"
fi

log NEW "$name"
echo "✔ workflow nuevo: $name"
