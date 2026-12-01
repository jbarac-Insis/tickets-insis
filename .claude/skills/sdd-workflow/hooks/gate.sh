#!/usr/bin/env bash
# HOOK · PreToolUse (matcher: Agent)
# Se dispara ANTES de que el coordinador lance un agente. Es el gate de aprobación:
# si algún paso previo (campo "after" de workflow.json) no tiene la aprobación humana
# registrada en el log, bloquea el lanzamiento (exit 2).
#
# Por qué un hook y no solo una instrucción en la skill: una instrucción es una sugerencia
# que el modelo podría saltearse; un hook se ejecuta siempre, sin depender del modelo.
#
# ¿A qué PASO corresponde el lanzamiento? Si el agente atiende un solo paso, es ése. Si atiende
# varios (el analista hace `proposal` y `specs`), el paso sale de la primera línea del prompt de
# delegación: "Paso: <id>". Si falta, se bloquea: sin saber el paso no se puede exigir nada.
source "$(dirname "$0")/lib.sh"

input=$(cat)
agent=$(jq -r '.tool_input.subagent_type // ""' <<<"$input")
prompt=$(jq -r '.tool_input.prompt // ""' <<<"$input")

candidates=$(jq -r --arg a "$agent" '.steps[] | select(.agent == $a) | .id' "$WORKFLOW_JSON")
[ -n "$candidates" ] || exit 0   # un agente que no es del workflow (por ejemplo Explore): no se controla

if [ "$(wc -l <<<"$candidates" | tr -d ' ')" -eq 1 ]; then
  step_id="$candidates"
else
  step_id=$(grep -m1 -oE '^[[:space:]]*Paso:[[:space:]]*[A-Za-z0-9_-]+' <<<"$prompt" | sed -E 's/^[[:space:]]*Paso:[[:space:]]*//')
  if ! grep -qx "$step_id" <<<"$candidates"; then
    log BLOCKED "$agent" "el prompt no indica el paso (Paso: <id>)"
    {
      echo "🚫 $agent atiende más de un paso ($(tr '\n' ' ' <<<"$candidates")) y el prompt no dice cuál."
      echo "La primera línea del prompt de delegación tiene que ser:  Paso: <id>"
    } >&2
    exit 2
  fi
fi

missing=""
for dep in $(ancestors "$step_id"); do
  is_done "$dep" || missing="$missing $dep"
done

if [ -n "$missing" ]; then
  log BLOCKED "$agent" "paso $step_id: falta aprobación de:$missing"
  {
    echo "🚫 No se puede lanzar $agent para el paso '$step_id': falta la aprobación humana de:$missing."
    echo "Pedila con AskUserQuestion y, si la persona aprueba, registrala con:"
    echo "  bash $SKILL_DIR/hooks/approve.sh <paso>"
  } >&2
  exit 2
fi

log LAUNCH "$step_id" "$agent"
exit 0
