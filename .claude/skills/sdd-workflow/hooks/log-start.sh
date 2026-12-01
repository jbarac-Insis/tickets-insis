#!/usr/bin/env bash
# HOOK · SubagentStart
# Se dispara cuando el coordinador lanza un agente. Solo OBSERVA: deja una línea START
# en el log, para que después se vea la línea de tiempo completa del workflow.
source "$(dirname "$0")/lib.sh"

agent=$(jq -r '.agent_type // "desconocido"')
log START "$agent"
exit 0
