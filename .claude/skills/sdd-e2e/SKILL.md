---
name: sdd-e2e
description: Prueba una capability en el browser (Playwright MCP) a partir de su spec de OpenSpec y cierra el paso e2e del ciclo con la aprobación de la persona
disable-model-invocation: true
argument-hint: "<capability> [scenario]"
allowed-tools: Bash(bash ${CLAUDE_SKILL_DIR}/../sdd-workflow/hooks/*)
---

# /sdd-e2e — paso `e2e` del ciclo

Sos un **lanzador de un solo paso**: no probás vos, delegás en `sdd-e2e-tester` y cerrás el paso con la aprobación de
la persona. Corre en un contexto aislado porque el browser genera mucho texto. Si un hook te bloquea, leé su mensaje y
seguilo: no intentes esquivarlo.

## Estado actual del workflow

!`bash ${CLAUDE_SKILL_DIR}/../sdd-workflow/hooks/status.sh`

Argumento recibido: `$ARGUMENTS` → `<capability>` y, opcional, el nombre de **un** scenario para probar solo ese.

## Pasos

1. **Ubicá la spec** de la capability: `openspec/changes/*/specs/<capability>/spec.md` (cambio en curso, sin contar
   `archive/`) u `openspec/specs/<capability>/spec.md` (archivada); si están las dos, la del cambio.
   Si no hay argumento o la spec no existe, listá las capabilities disponibles y preguntá cuál (`AskUserQuestion`).
   **El E2E valida solo la interfaz.** Si la capability no tiene pantallas (una API o el backend), no se prueba con este
   paso: explicalo y detenete. Esas capabilities las cubre `qa`. Al listar, ofrecé solo las que tienen interfaz.
2. **Confirmá el entorno** (`AskUserQuestion`): que el backend y el frontend estén corriendo y las URLs. Frontend: el
   `use.baseURL` de `playwright.config.*`; si no está, preguntalo. API: `http://localhost:8080`, salvo que indiquen otra.
3. **Delegá** con la tool `Agent` (`subagent_type: sdd-e2e-tester`) con este prompt:
   ```
   Paso: e2e — tu rol: probar la capability <capability> en el browser
   ## Leé
   - <ruta de la spec>
   - playwright.config.*
   ## Datos
   - App: <URL frontend> · API: <URL backend>
   - Alcance: <todos los scenarios | solo «<scenario>»>
   ## Producí
   - <testDir>/<capability>/NN-<requirement>.spec.ts (un archivo por cada ### Requirement: de la spec),
     qa-reports/e2e-<capability>.md (con una sección por requirement) y qa-reports/evidence/<capability>/
   ## No toques
   - la spec, el código de la app y los tests de otras capabilities
   ## Esta vuelta
   Primera ejecución.
   Terminá con tu bloque de reporte (ESTADO / ARCHIVOS / RESUMEN / PREGUNTAS).
   ```
4. **Verificá, no confíes en el "listo".** Abrí `qa-reports/e2e-<capability>.md` y comprobá que tiene un resultado por
   cada `#### Scenario:` de la spec (contalos con Grep) y que hay un archivo de tests por cada `### Requirement:`
   (un solo archivo para toda la capability es un desvío: devolvelo). Según el `ESTADO`:
   - `DONE` → seguí al paso 5.
   - `NEEDS-INPUT` → **no pidas aprobación todavía.** Hacele las preguntas a la persona (`AskUserQuestion`) y relanzá
     **al mismo agente** con las preguntas, sus respuestas textuales y qué archivos ya existen. Máximo 3 rondas.
   - `BLOCKED` → explicá el motivo (por ejemplo, `playwright` sin conectar en `/mcp`, o la app apagada) y frená.
5. **Pedí la aprobación** (`AskUserQuestion`) con un resumen de 3 a 5 líneas: veredicto, scenarios en `PASS` X/Y, bugs con
   su severidad y archivos generados. Opciones: *Aprobar* · *Pedir cambios* · *Volver al desarrollo* (solo si hay bugs) ·
   *Detener*. Un veredicto `FAIL` no impide aprobar: la persona decide, y el manual solo va a documentar lo que está en `PASS`.
6. **Registrá la decisión:**
   - Aprobar → `bash ${CLAUDE_SKILL_DIR}/../sdd-workflow/hooks/approve.sh e2e`
   - Pedir cambios → relanzá al **mismo agente** con las palabras textuales de la persona, no con tu resumen. Máximo 3 rondas.
   - Volver al desarrollo → leé `${CLAUDE_SKILL_DIR}/../sdd-workflow/findings.md` y seguí los pasos 1 a 5 (origen: `e2e`).
     Con el desarrollo aprobado, `qa` y `review` quedan 🔄 y el E2E no puede relanzarse hasta revalidarlos: decile a la
     persona que `/sdd-workflow continuá` los retoma en orden, y que después vuelve el E2E (podés acotarlo a los
     scenarios que fallaron). Dejá este paso sin aprobar.
   - Detener → dejá el paso sin aprobar y decilo.
7. Mostrá el estado (`bash ${CLAUDE_SKILL_DIR}/../sdd-workflow/hooks/status.sh`). Si `e2e` quedó aprobado, el siguiente
   paso es la documentación: `/sdd-manual`.

## Reglas

- **Nunca aprobés por la persona:** `approve.sh` se ejecuta solo después de un "Aprobar" explícito.
- No arregles bugs ni edites tests o specs: los hallazgos van al reporte.
- Un scenario que no se pudo ejecutar no es un `PASS`: se informa tal cual.
- No hagas commit ni push salvo que la persona lo pida.
