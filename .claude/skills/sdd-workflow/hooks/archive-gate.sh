#!/usr/bin/env bash
# HOOK · PreToolUse (matcher: Bash)
# Se dispara ANTES de cada comando de Bash. Si el comando es `openspec archive`, bloquea el archivado
# mientras el workflow en curso no tenga la aprobación final (exit 2). La aprobación final exige que
# todos los pasos estén aprobados o salteados: sin E2E ni documentación, el cambio no se archiva.
#
# Un workflow en curso es el que tiene un log con un NEW y sin un `APPROVED final` posterior. Si no hay
# log (no se corrió /sdd-workflow en este proyecto), no hay ciclo que proteger y no se bloquea.
source "$(dirname "$0")/lib.sh"

input=$(cat)
cmd=$(jq -r '.tool_input.command // ""' <<<"$input")

grep -qE '(^|[;&|(]|[[:space:]])openspec[[:space:]]+archive([[:space:]]|$)' <<<"$cmd" || exit 0
[ -f "$LOG_FILE" ] || exit 0

new_line=$(awk -F' [|] ' '{ e = $2; gsub(/^ +| +$/, "", e) } e == "NEW" { n = NR } END { print n + 0 }' "$LOG_FILE")
[ "$new_line" -gt 0 ] || exit 0

final_line=$(last_line APPROVED final)
if [ "$final_line" -gt "$new_line" ]; then
  exit 0
fi

pending=""
for s in $(jq -r '.steps[].id' "$WORKFLOW_JSON"); do
  is_done "$s" || pending="$pending $s"
done

log BLOCKED "openspec archive" "sin aprobación final${pending:+; pasos pendientes:$pending}"
{
  echo "🚫 No se puede archivar el cambio: todavía no tiene la aprobación final."
  [ -n "$pending" ] && echo "Pasos sin aprobar o salteados:$pending."
  echo "Completá los pasos que faltan (por ejemplo /sdd-e2e y /sdd-manual) y cerrá con /sdd-workflow continuá."
} >&2
exit 2
