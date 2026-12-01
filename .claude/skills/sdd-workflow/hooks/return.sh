#!/usr/bin/env bash
# NO es un hook: lo ejecuta el coordinador cuando la persona elige "Volver al desarrollo" ante los hallazgos de un paso.
#
#   return.sh <paso-origen> <paso-destino> "<motivo>"
#
# Valida la devolución contra "findings_to" de workflow.json (qué pasos pueden recibir los hallazgos de cuál) y deja la
# línea RETURNED en el log. No relanza nada: el agente de desarrollo se lanza después, con la tool Agent. Cuando el
# gate lo lance de nuevo, los pasos que dependen de él quedan desactualizados (STALE) y hay que revalidarlos.
source "$(dirname "$0")/lib.sh"

from="${1:?Uso: return.sh <paso-origen> <paso-destino> [motivo]}"
to="${2:?Uso: return.sh <paso-origen> <paso-destino> [motivo]}"
why="${3:-sin motivo}"

src=$(jq -c --arg id "$from" '.steps[] | select(.id == $id)' "$WORKFLOW_JSON")
if [ -z "$src" ]; then
  echo "Paso desconocido: '$from'. Pasos válidos: $(jq -r '[.steps[].id] | join(", ")' "$WORKFLOW_JSON")" >&2
  exit 1
fi

allowed=$(jq -r '.findings_to // [] | .[]' <<<"$src")
if [ -z "$allowed" ]; then
  echo "El paso '$from' no devuelve hallazgos al desarrollo." >&2
  exit 1
fi
if ! grep -qx "$to" <<<"$allowed"; then
  echo "El paso '$from' solo puede devolver hallazgos a: $(tr '\n' ' ' <<<"$allowed")." >&2
  exit 1
fi
if [ "$(step_state "$to")" = "SKIPPED" ]; then
  echo "El paso '$to' está salteado en este cambio. Decidí con la persona si hay que ejecutarlo o a quién devolverle el hallazgo." >&2
  exit 1
fi
if [ "$(step_stop "$from")" -eq 0 ]; then
  echo "El paso '$from' todavía no terminó una ejecución: no hay un reporte que devolver." >&2
  exit 1
fi

log RETURNED "$from -> $to" "$why"
n=$(awk -F' [|] ' '{ e = $2; gsub(/^ +| +$/, "", e) } e == "NEW" { c = 0 } e == "RETURNED" { c++ } END { print c + 0 }' "$LOG_FILE")
echo "✔ hallazgos de '$from' devueltos a '$to' (devolución $n de este ciclo)"
