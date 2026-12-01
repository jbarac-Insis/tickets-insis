#!/usr/bin/env bash
# HOOK · SubagentStop
# Se dispara cuando un agente termina. Hace dos cosas:
#   1. OBSERVA: guarda en el log un resumen de lo que respondió y se lo muestra a la persona.
#   2. HACE CUMPLIR UN CONTRATO: si el agente no cerró con el bloque de reporte (ESTADO: ...),
#      lo bloquea (exit 2) y el agente tiene que completarlo antes de poder terminar.
source "$(dirname "$0")/lib.sh"

input=$(cat)
agent=$(jq -r '.agent_type // "desconocido"' <<<"$input")
msg=$(jq -r '.last_assistant_message // ""' <<<"$input")
already_blocked=$(jq -r '.stop_hook_active // false' <<<"$input")
transcript=$(jq -r '.agent_transcript_path // ""' <<<"$input")

flat() { tr '\n' ' ' | sed 's/  */ /g; s/^ //; s/ $//'; }

estado_de() { grep -Eo 'ESTADO[[:space:]*:]+(DONE|BLOCKED|NEEDS-INPUT)' <<<"$1" | head -1 | grep -Eo '(DONE|BLOCKED|NEEDS-INPUT)'; }

# Un subagente que entrega su informe con la tool SubagentHandback puede terminar sin mensaje de texto final: en
# `last_assistant_message` queda solo su texto de cierre y el informe está en esa llamada, dentro de la transcripción
# del subagente (JSONL: type "assistant" → message.content[] → tool_use SubagentHandback → input.message).
informe_entregado() {
  [ -n "$transcript" ] && [ -f "$transcript" ] || return 0
  jq -rs '[.[] | select(.type == "assistant") | .message.content[]?
           | select(.type == "tool_use" and .name == "SubagentHandback") | .input.message // empty] | last // ""' \
    "$transcript" 2>/dev/null
}

estado=$(estado_de "$msg")

# Sin bloque en el texto: se lo busca en el informe entregado. La transcripción se escribe de forma asíncrona y puede ir
# unos instantes por detrás del hook, así que se reintenta antes de dar el reporte por faltante.
if [ -z "$estado" ] && [ -n "$transcript" ]; then
  for _ in 1 2 3 4 5 6; do
    entregado=$(informe_entregado)
    estado=$(estado_de "$entregado")
    [ -n "$estado" ] && { msg="$entregado"; break; }
    sleep 0.5
  done
fi

# El contrato falló: el agente no entregó el reporte. Lo devolvemos UNA vez
# (stop_hook_active evita un bucle infinito si insiste en no entregarlo).
if [ -z "$estado" ] && [ "$already_blocked" != "true" ]; then
  log INVALID "$agent" "terminó sin bloque ESTADO; se le pidió completarlo"
  echo "Tu respuesta no termina con el bloque de reporte. Agregalo: ESTADO (DONE|BLOCKED|NEEDS-INPUT), ARCHIVOS, RESUMEN y, si hace falta, PREGUNTAS." >&2
  exit 2
fi

# Resumen = lo que haya después de "RESUMEN:" (hasta el siguiente campo); si no hay, la respuesta entera.
resumen=$(awk '
  /^[[:space:]*#>-]*RESUMEN/ { f = 1; sub(/^[^:]*:[*[:space:]]*/, "") }
  f && /^[[:space:]*#>-]*(PREGUNTAS|ARCHIVOS|ESTADO)/ { f = 0 }
  f { print }' <<<"$msg" | flat)
[ -n "$resumen" ] || resumen=$(flat <<<"$msg")
resumen="${resumen:0:300}"

log STOP "$agent" "ESTADO: ${estado:-sin-reporte} · $resumen"

jq -n --arg m "📝 $agent terminó [${estado:-sin reporte}] — $resumen" '{systemMessage: $m}'
exit 0
