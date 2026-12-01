#!/usr/bin/env bash
# NO es un hook: muestra el estado del workflow derivándolo del log.
# La skill lo ejecuta al invocarse (inyección dinámica de contexto), así el coordinador
# arranca sabiendo en qué paso quedó el workflow, sin ningún archivo de estado aparte.
source "$(dirname "$0")/lib.sh"

label() {
  case "$1" in
    APPROVED) echo "✅ aprobado" ;;
    SKIPPED)  echo "⏭  salteado" ;;
    WAITING)  case "$2" in
                NEEDS-INPUT) echo "❓ terminó con preguntas: faltan tus respuestas" ;;
                BLOCKED)     echo "⚠  terminó bloqueado: hay que resolverlo" ;;
                *)           echo "⏳ terminó, falta tu aprobación" ;;
              esac ;;
    RUNNING)  echo "▶  en ejecución" ;;
    STALE)    echo "🔄 desactualizado: se rehizo un paso anterior" ;;
    *)        echo "·  pendiente" ;;
  esac
}

if [ ! -f "$LOG_FILE" ]; then
  echo "Todavía no hay actividad: el workflow no arrancó (no existe $LOG_FILE)."
  exit 0
fi

change=$(awk -F' [|] ' '$2 ~ /^NEW/ { n = $3; gsub(/ +$/, "", n) } END { print n }' "$LOG_FILE")
[ -n "$change" ] && echo "Cambio: $change" && echo
printf '%-10s %-26s %s\n' PASO AGENTE ESTADO
next=""
while read -r id; do
  state=$(step_state "$id")
  printf '%-10s %-26s %s\n' "$id" "$(step_agent "$id")" "$(label "$state" "$(step_estado "$id")")"
  if [ -z "$next" ] && { [ "$state" = "PENDING" ] || [ "$state" = "STALE" ]; }; then
    ready=1
    for dep in $(ancestors "$id"); do
      is_done "$dep" || ready=0
    done
    [ "$ready" = 1 ] && next="$id"
  fi
done < <(jq -r '.steps[].id' "$WORKFLOW_JSON")

all_done=1
while read -r id; do
  is_done "$id" || all_done=0
done < <(jq -r '.steps[].id' "$WORKFLOW_JSON")
new_line=$(awk -F' [|] ' '{ e = $2; gsub(/^ +| +$/, "", e) } e == "NEW" { n = NR } END { print n + 0 }' "$LOG_FILE")

echo
if [ "$(last_line APPROVED final)" -gt "$new_line" ]; then
  echo "Cambio cerrado: la aprobación final está registrada."
elif [ -n "$next" ]; then
  echo "Siguiente paso: $next"
elif [ "$all_done" = 1 ]; then
  echo "Todos los pasos están aprobados o salteados: falta el cierre (aprobación final y archivar)."
else
  echo "No hay un paso listo para lanzar (revisá los que esperan aprobación)."
fi
echo "Log completo: $LOG_FILE"
