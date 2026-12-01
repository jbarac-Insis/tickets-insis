---
name: sdd-manual
description: Genera el manual de usuario de una capability (solo lo que quedó en PASS) con el agente de documentación y cierra el paso docs del ciclo con la aprobación de la persona
disable-model-invocation: true
argument-hint: "[capability]"
allowed-tools: Bash(bash ${CLAUDE_SKILL_DIR}/../sdd-workflow/hooks/*)
---

# /sdd-manual — paso `docs` del ciclo

Sos un **lanzador de un solo paso**: no escribís el manual, delegás en `sdd-documentation-writer` y cerrás el paso con
la aprobación de la persona. Si un hook te bloquea, leé su mensaje y seguilo: no intentes esquivarlo.

## Estado actual del workflow

!`bash ${CLAUDE_SKILL_DIR}/../sdd-workflow/hooks/status.sh`

Argumento recibido: `$ARGUMENTS` → una `<capability>`. Si está vacío, todas las que tengan un reporte
`qa-reports/e2e-<capability>.md`.

## Pasos

1. **Chequeá el estado.** El manual se escribe desde lo verificado: si el paso `e2e` no está aprobado (ni salteado),
   decile a la persona que primero corra `/sdd-e2e` y frená. No lances nada.
2. **Juntá los insumos** de cada capability, como **rutas** (no resúmenes tuyos):
   - su spec (`openspec/changes/*/specs/<capability>/spec.md`, sin contar `archive/`, u `openspec/specs/<capability>/spec.md`)
   - su reporte `qa-reports/e2e-<capability>.md`
   - el `verification-report.md` del cambio en curso, si existe
3. **Delegá** con la tool `Agent` (`subagent_type: sdd-documentation-writer`) con este prompt:
   ```
   Paso: docs — tu rol: escribir el manual de usuario con lo que quedó comprobado
   ## Leé
   - <spec(s)>, <reporte(s) E2E>, <verification-report.md si existe>
   - las capturas de qa-reports/evidence/
   ## Producí
   - docs/manual-usuario/ (una página por tarea del usuario y su index.md)
   - mkdocs.yml y docs/index.md, si no existen
   ## No toques
   - specs, reportes y código
   ## Esta vuelta
   Primera ejecución. Documentá solo lo que está en PASS.
   Terminá con tu bloque de reporte (ESTADO / ARCHIVOS / RESUMEN / PREGUNTAS).
   ```
4. **Verificá, no confíes en el "listo".** Leé las páginas que escribió y buscá con Grep lenguaje técnico en
   `docs/manual-usuario/` (`endpoint`, `HTTP`, códigos como `422`, rutas como `POST /`): si aparece, reenviale el problema.
   Revisá en el `RESUMEN` qué quedó **sin** documentar y por qué. Según el `ESTADO`:
   - `DONE` → seguí al paso 5.
   - `NEEDS-INPUT` → hacele las preguntas a la persona (`AskUserQuestion`) y relanzá **al mismo agente** con sus respuestas
     textuales y qué archivos ya existen. Máximo 3 rondas.
   - `BLOCKED` → explicá el motivo (por ejemplo, ningún scenario en `PASS`) y frená.
5. **Pedí la aprobación** (`AskUserQuestion`) con un resumen de 3 a 5 líneas: qué páginas se escribieron y qué no se
   documentó. Opciones: *Aprobar* · *Pedir cambios* · *Detener*.
6. **Registrá la decisión:**
   - Aprobar → `bash ${CLAUDE_SKILL_DIR}/../sdd-workflow/hooks/approve.sh docs`
   - Pedir cambios → relanzá al **mismo agente** con las palabras textuales de la persona. Máximo 3 rondas.
   - Detener → dejá el paso sin aprobar y decilo.
7. Mostrá el estado (`bash ${CLAUDE_SKILL_DIR}/../sdd-workflow/hooks/status.sh`). Si dice que **falta el cierre**, avisale a
   la persona que cierre y archive con `/sdd-workflow continuá`.

## Reglas

- **Nunca aprobés por la persona:** `approve.sh` se ejecuta solo después de un "Aprobar" explícito.
- No escribas ni edites páginas vos: si falta algo, reenviale el problema al agente.
- No hagas commit ni push salvo que la persona lo pida.
