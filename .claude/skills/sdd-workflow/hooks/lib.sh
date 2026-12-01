#!/usr/bin/env bash
# lib.sh — funciones compartidas por los hooks del workflow.
# Se carga con `source`; no se ejecuta solo.
#
# Idea central: el log (.sdd/workflow.log) es la ÚNICA fuente de estado.
# Cada hook escribe líneas en él, y el estado de cada paso se deriva de esas líneas.
#
# Un agente puede atender más de un paso (el analista hace `proposal` y `specs`), así que el log
# no se puede organizar por agente. El gate escribe un LAUNCH con el id del PASO cada vez que deja
# lanzar un agente; el STOP del agente que viene después cierra esa ejecución.

command -v jq >/dev/null || { echo "sdd-workflow: falta 'jq' (brew install jq)" >&2; exit 1; }

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKFLOW_JSON="$SKILL_DIR/workflow.json"
PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
LOG_FILE="$PROJECT_DIR/$(jq -r '.log' "$WORKFLOW_JSON")"

# log EVENTO NOMBRE [DETALLE]  →  agrega una línea:  fecha | EVENTO | nombre | detalle
log() {
  mkdir -p "$(dirname "$LOG_FILE")"
  printf '%s | %-8s | %s%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1" "$2" "${3:+ | $3}" >> "$LOG_FILE"
}

# last_line EVENTOS NOMBRE  →  número de la última línea del log con ese evento y nombre (0 si no hay)
last_line() {
  [ -f "$LOG_FILE" ] || { echo 0; return; }
  awk -F' [|] ' -v ev="$1" -v nm="$2" '
    { e = $2; n = $3; gsub(/^ +| +$/, "", e); gsub(/^ +| +$/, "", n) }
    e ~ "^(" ev ")$" && n == nm { last = NR }
    END { print last + 0 }' "$LOG_FILE"
}

# first_line_after LINEA EVENTOS NOMBRE  →  número de la primera línea POSTERIOR a LINEA con ese evento y nombre (0 si no hay)
first_line_after() {
  [ -f "$LOG_FILE" ] || { echo 0; return; }
  awk -F' [|] ' -v after="$1" -v ev="$2" -v nm="$3" '
    { e = $2; n = $3; gsub(/^ +| +$/, "", e); gsub(/^ +| +$/, "", n) }
    NR > after && e ~ "^(" ev ")$" && n == nm { print NR; found = 1; exit }
    END { if (!found) print 0 }' "$LOG_FILE"
}

step_agent() { jq -r --arg id "$1" '.steps[] | select(.id==$id) | .agent' "$WORKFLOW_JSON"; }

# step_stop ID  →  línea del STOP que cerró la última ejecución del paso (0 si no terminó)
step_stop() {
  local launch
  launch=$(last_line LAUNCH "$1")
  [ "$launch" -gt 0 ] || { echo 0; return; }
  first_line_after "$launch" STOP "$(step_agent "$1")"
}

# step_estado ID  →  el ESTADO del último reporte del paso: DONE, BLOCKED, NEEDS-INPUT o sin-reporte
#                    (vacío si el paso todavía no terminó)
step_estado() {
  local stop
  stop=$(step_stop "$1")
  [ "$stop" -gt 0 ] || return 0
  sed -n "${stop}p" "$LOG_FILE" | grep -oE 'ESTADO: [A-Za-z-]+' | head -1 | sed 's/ESTADO: //'
}

# _step_state_raw ID  →  APPROVED | SKIPPED | WAITING | RUNNING | PENDING, mirando solo los eventos del propio paso
#   RUNNING  : se lanzó el agente del paso y todavía no terminó
#   WAITING  : el agente terminó y falta la aprobación humana
#   APPROVED : hay una aprobación POSTERIOR al STOP de la última ejecución
_step_state_raw() {
  local id="$1" launch stop ok
  launch=$(last_line LAUNCH "$id")
  stop=$(step_stop "$id")
  ok=$(last_line "APPROVED|SKIPPED" "$id")
  if   [ "$launch" -gt 0 ] && [ "$stop" -eq 0 ] && [ "$launch" -gt "$ok" ]; then echo RUNNING
  elif [ "$ok" -gt 0 ] && [ "$ok" -gt "$stop" ]; then
    sed -n "${ok}p" "$LOG_FILE" | awk -F' [|] ' '{ gsub(/ +$/, "", $2); print $2 }'
  elif [ "$stop" -gt 0 ] && [ "$stop" -gt "$ok" ]; then echo WAITING
  else echo PENDING
  fi
}

# step_state ID  →  lo mismo que _step_state_raw, más STALE
#   STALE : el paso estaba aprobado, salteado o esperando aprobación, pero alguno de sus predecesores se volvió a
#           lanzar DESPUÉS (por ejemplo, un desarrollador al que se le devolvieron hallazgos). Lo que se validó ya no
#           corresponde al código actual: hay que volver a correrlo, o que la persona lo apruebe igual a conciencia.
step_state() {
  local st ref dep
  st=$(_step_state_raw "$1")
  case "$st" in
    APPROVED|SKIPPED) ref=$(last_line "APPROVED|SKIPPED" "$1") ;;
    WAITING)          ref=$(step_stop "$1") ;;
    *)                echo "$st"; return ;;
  esac
  for dep in $(ancestors "$1"); do
    [ "$(last_line LAUNCH "$dep")" -gt "$ref" ] && { echo STALE; return; }
  done
  echo "$st"
}

# is_done ID  →  éxito si el paso está aprobado o salteado (y al día)
is_done() { case "$(step_state "$1")" in APPROVED|SKIPPED) return 0 ;; *) return 1 ;; esac; }

# ancestors ID  →  todos los pasos previos, directos o indirectos (la cadena completa de "after").
# Se exige la cadena entera, no solo el paso anterior: si se vuelve a correr "specs",
# todo lo que viene después queda bloqueado hasta que se re-apruebe.
ancestors() {
  jq -r --arg id "$1" '
    . as $w
    | def anc($i): ($w.steps[] | select(.id == $i) | .after[]) as $d | $d, anc($d);
      [anc($id)] | unique | .[]' "$WORKFLOW_JSON"
}
