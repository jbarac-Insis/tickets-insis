#!/usr/bin/env bash
# NO es un hook: lo ejecuta el coordinador DESPUÉS de que la persona aprobó un paso.
#
#   approve.sh <paso>         registra la aprobación del paso
#   approve.sh <paso> skip    saltea un paso opcional (por ejemplo, frontend) o uno que solo aplica con interfaz (e2e, docs)
#   approve.sh final          registra la aprobación final (antes de archivar): exige todos los pasos aprobados o salteados
#
# Deja la línea en el log; el hook gate.sh la lee para dejar pasar al paso siguiente.
source "$(dirname "$0")/lib.sh"

id="${1:?Uso: approve.sh <paso> [skip]}"
mode="${2:-approve}"

if [ "$id" = "final" ]; then
  # El cierre exige el ciclo completo: ningún cambio se archiva sin haber pasado por todos los pasos
  # (incluidos el E2E y la documentación de usuario, salvo que el cambio no tenga interfaz).
  pending=""
  for s in $(jq -r '.steps[].id' "$WORKFLOW_JSON"); do
    is_done "$s" || pending="$pending $s"
  done
  if [ -n "$pending" ]; then
    echo "No se puede registrar la aprobación final: faltan pasos aprobados o salteados:$pending." >&2
    exit 1
  fi
  log APPROVED final "aprobación final de la persona"
  echo "✔ registrado en $LOG_FILE"
  exit 0
fi

step=$(jq -c --arg id "$id" '.steps[] | select(.id == $id)' "$WORKFLOW_JSON")
if [ -z "$step" ]; then
  echo "Paso desconocido: '$id'. Pasos válidos: $(jq -r '[.steps[].id] | join(", ")' "$WORKFLOW_JSON"), final" >&2
  exit 1
fi

if [ "$mode" = "skip" ]; then
  optional=$(jq -r '.optional // false' <<<"$step")
  conditions=$(jq -r '.skip_if // [] | .[]' <<<"$step")
  if [ "$optional" != "true" ] && [ -z "$conditions" ]; then
    echo "El paso '$id' no es opcional: no se puede saltear." >&2
    exit 1
  fi
  # Un paso con "skip_if" (e2e, docs) solo se saltea si esos pasos ya se saltearon: un cambio sin
  # interfaz (frontend salteado) no tiene qué probar en el browser ni qué documentar para el usuario.
  for cond in $conditions; do
    if [ "$(step_state "$cond")" != "SKIPPED" ]; then
      echo "No se puede saltear '$id': solo se saltea si el cambio no tiene interfaz (el paso '$cond' tiene que estar salteado)." >&2
      exit 1
    fi
  done
  if [ "$optional" = "true" ]; then
    # Los pasos opcionales que dependen de lo mismo (backend y frontend) no se pueden saltear
    # todos juntos: un cambio sin código no tiene qué verificar ni revisar.
    siblings=$(jq -r --arg id "$id" --argjson me "$step" \
        '.steps[] | select(.id != $id and .optional == true and .after == $me.after) | .id' "$WORKFLOW_JSON")
    if [ -n "$siblings" ]; then
      alive=0
      for sib in $siblings; do
        [ "$(step_state "$sib")" != "SKIPPED" ] && alive=1
      done
      if [ "$alive" = 0 ]; then
        echo "No se puede saltear '$id': ya se salteó todo lo que corre en paralelo con él. Al menos uno de esos pasos tiene que ejecutarse." >&2
        exit 1
      fi
    fi
  fi
  log SKIPPED "$id" "salteado por decisión de la persona"
else
  if [ "$(step_stop "$id")" -eq 0 ]; then
    echo "No se puede aprobar '$id': su agente ($(jq -r '.agent' <<<"$step")) todavía no terminó una ejecución de ese paso." >&2
    exit 1
  fi
  # Un paso que terminó con preguntas abiertas (NEEDS-INPUT) o bloqueado no se puede aprobar:
  # primero hay que responderle al agente y relanzarlo.
  estado=$(step_estado "$id")
  if [ -n "$estado" ] && [ "$estado" != "DONE" ]; then
    echo "No se puede aprobar '$id': el último reporte del agente es $estado. Resolvé sus preguntas y relanzalo antes de aprobar." >&2
    exit 1
  fi
  log APPROVED "$id" "aprobado por la persona"
fi
echo "✔ registrado en $LOG_FILE"
