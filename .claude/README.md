# Herramientas de IA del Taller 6

El kit del T5 (`ia-tools-v2`) **completo**, con dos pasos más en el ciclo: **E2E** (probar en el browser) y **manual de
usuario** (documentar solo lo comprobado). Los criterios de prueba son las **specs de OpenSpec** que genera el propio
workflow, no una lista aparte.

```mermaid
flowchart LR
    A["proposal → specs → design"] --> B["backend / frontend"] --> Q["qa"] --> R["review"]
    R --> E["<b>e2e</b><br/>sdd-e2e-tester"]
    E --> D["<b>docs</b><br/>sdd-documentation-writer"]
    D --> C["cierre · archivar"]
```

**Regla del ciclo:** un cambio **no se archiva** sin haber pasado por el E2E y por la documentación de usuario. Si el
cambio no tiene interfaz (`frontend` salteado), esos dos pasos se pueden saltear.

## Instalación

Los archivos van bajo `.claude/`, igual que en el T5.

**Si ya tenés el kit del T5 instalado**, copiá lo nuevo o modificado:

| Archivo | Estado | Qué cambia |
|---------|--------|------------|
| `agents/sdd-e2e-tester.md` | nuevo | Prueba una capability en el browser, deja los tests y el reporte |
| `agents/sdd-documentation-writer.md` | modificado | Lee también los reportes E2E; escribe con las skills del manual y de MkDocs |
| `agents/sdd-qa-engineer.md` | modificado | Ya **no** ejecuta los E2E (es el paso `e2e`); cada problema lleva su **área** (`backend` o `frontend`) |
| `agents/sdd-code-reviewer.md` | modificado | Cada hallazgo lleva su **área** |
| `agents/sdd-backend-dev.md`, `agents/sdd-frontend-dev.md` | modificado | Saben corregir **hallazgos devueltos**: solo eso, con un test de regresión |
| `skills/sdd-e2e/`, `skills/sdd-manual/` | nuevo | Comandos `/sdd-e2e` y `/sdd-manual`: corren un paso suelto y lo cierran con tu aprobación |
| `skills/sdd-e2e-report/`, `skills/sdd-bug-report/` | nuevo | Plantilla del reporte E2E y del listado de bugs |
| `skills/sdd-user-manual/`, `skills/sdd-mkdocs/` | nuevo | Plantilla de la página de manual y mecánica de MkDocs |
| `skills/playwright-*/` | nuevo | Tres skills de Playwright, escritas sobre scenarios de OpenSpec |
| `skills/sdd-workflow/SKILL.md` | modificado | Paso `e2e` y reglas de cierre |
| `skills/sdd-workflow/workflow.json` | modificado | Paso `e2e` después de `review`; `docs` después de `e2e`; `skip_if` |
| `skills/sdd-workflow/hooks/approve.sh` | modificado | El cierre exige todos los pasos; `e2e` y `docs` solo se saltean sin interfaz |
| `skills/sdd-workflow/hooks/status.sh` | modificado | Muestra "falta el cierre" y "cambio cerrado" |
| `skills/sdd-workflow/hooks/archive-gate.sh` | nuevo | Bloquea `openspec archive` sin la aprobación final |
| `skills/sdd-workflow/hooks/lib.sh` | modificado | Estado `STALE` (🔄): un paso queda desactualizado si un predecesor se volvió a correr |
| `skills/sdd-workflow/hooks/return.sh` | nuevo | Registra la devolución de hallazgos al desarrollo, validada contra `findings_to` |
| `skills/sdd-workflow/findings.md` | nuevo | Guía de cómo devolver hallazgos y revalidar (la usan el coordinador y `/sdd-e2e`) |
| `skills/sdd-workflow/delegation-template.md` | modificado | Variante *devolución de hallazgos* |
| `settings.json` | modificado | Hook `archive-gate` y permisos para `npx playwright` y el MCP de Playwright (`mcp__playwright`) |
| `CLAUDE.md` | modificado | Sección de E2E y manual |

**Si arrancás de cero**, copiá todo este directorio como en el T5: `agents/` y `skills/` a `.claude/`, `settings.json` a
`.claude/settings.json` (si ya tenés uno, copiá solo `permissions` y `hooks`) y `CLAUDE.md` a la raíz.

Requisitos del T5: [`jq`](https://jqlang.github.io/jq/), el CLI de OpenSpec con `openspec init`, y **aceptar el diálogo de
confianza** al abrir el proyecto (sin eso Claude Code ignora los permisos de `settings.json`). Además:

- **Playwright:** ya viene configurado en la raíz (`package.json`, `package-lock.json` y `playwright.config.ts`, con
  `testDir: 'e2e'`). Solo falta `npm install`, que descarga también Chromium (script `postinstall`).
- **MCP de Playwright:** `claude mcp add --transport stdio playwright --scope project -- npx -y @playwright/mcp@latest`
  (ya declarado en `.mcp.json`) y confirmar `connected` con `/mcp`. Las tools quedan como `mcp__playwright__browser_*`.
- **La app y el backend corriendo** para el paso `e2e`.
- **MkDocs (opcional):** solo para ver o verificar el sitio. Hace falta Python (`pip install mkdocs`, o `uvx --from mkdocs mkdocs …`).
  Escribir el manual no lo requiere.

## Cómo se usa

```
/sdd-workflow <brief>              # el ciclo completo, con el paso e2e y el paso docs
/sdd-workflow continuá             # retomar donde quedó (también para cerrar y archivar)
/sdd-e2e <capability> [scenario]   # solo el paso e2e: prueba una capability (o un scenario)
/sdd-manual [capability]           # solo el paso docs: manual de lo que quedó en PASS
```

`<capability>` es el nombre de la carpeta de la spec: `openspec/changes/<name>/specs/<capability>/` si el cambio está en
curso, u `openspec/specs/<capability>/` si ya se archivó.

Los comandos sueltos hacen lo mismo que el coordinador en esos pasos: delegan en el agente, verifican el resultado y piden
**tu aprobación**. Nunca aprueban solos.

## Qué garantizan los hooks

| Hook | Garantiza |
|------|-----------|
| `gate.sh` | Ningún agente arranca sin los pasos previos aprobados. El E2E espera a `review` y el documentador, al `e2e` |
| `approve.sh` | Un paso con preguntas abiertas no se aprueba; `e2e` y `docs` solo se saltean sin interfaz; el cierre exige todos los pasos |
| `archive-gate.sh` | `openspec archive` no se ejecuta sin la aprobación final |
| `log-start.sh`, `log-stop.sh` | Todo queda en `.sdd/workflow.log` y cada agente cierra con el bloque `ESTADO` |
| `lib.sh` (estado `STALE`) | Si se vuelve a correr un paso, lo que depende de él queda 🔄: el gate no deja lanzar lo siguiente, y el cierre y el archivado se bloquean hasta revalidar |

> Los hooks leen `.sdd/workflow.log`, no las specs ni el código. Un proyecto copiado sin su `.sdd/` no tiene ninguna aprobación
> registrada y el gate bloquea todo: el log tiene que viajar con el repo.

## Devolver hallazgos al desarrollo

Los reportes de `qa`, `review` y `e2e` pueden traer hallazgos (`FAIL`, `MUST FIX`, bugs). Al aprobar el paso, además de
*Aprobar*, *Pedir cambios* y *Detener*, aparece **Volver al desarrollo**:

```
hallazgo (qa / review / e2e) → return.sh → backend o frontend corrige → qa → review → e2e → docs
                                              (según el área)          └── 🔄 hasta revalidar ──┘
```

- Cada hallazgo trae su **área** (`backend` o `frontend`). `workflow.json` declara en `findings_to` a qué pasos puede
  devolver cada uno, y `return.sh` lo valida y deja una línea `RETURNED` en el log.
- El flujo no tiene ciclos: devolver es **volver a correr** `backend` o `frontend`. Lo que depende de ellos queda 🔄 y hay
  que revalidarlo (volver a correrlo, o aprobarlo igual: decisión de la persona, que queda en el log). El E2E puede
  repetirse solo para los scenarios que fallaron.
- Máximo 3 devoluciones por ciclo. El procedimiento completo está en `skills/sdd-workflow/findings.md`.

## Preparar el repo de clase (instructor)

La clase práctica retoma un cambio **parado antes del E2E**, para que los participantes vean al agente E2E y al documentador
sin repetir todo el workflow.

1. Con el kit completo instalado, corré `/sdd-workflow ia-tools/examples/brief-repo-de-clase.md` (el pedido: asientos contables con
   H2 en memoria, backend **y** frontend; el E2E necesita UI). Aprobá cada paso hasta `review` inclusive. Cuando el coordinador
   ofrezca `e2e`, elegí *Detener*. **No archives.**
2. Comprobá con `/sdd-workflow status`: todo aprobado hasta `qa` y `review`; `e2e` y `docs` pendientes; sin cierre.
3. Dejá la app lista: backend y frontend arrancan con un comando cada uno, y Playwright está inicializado
   (`package.json`, `package-lock.json` y `playwright.config.ts` con `testDir: 'e2e'` y el `baseURL` del frontend; sin
   `node_modules`: lo crea el `npm install` de cada participante).
4. Commiteá **todo lo que viaja**: el código, `openspec/` (incluido el cambio sin archivar), `.claude/`, `CLAUDE.md` y
   **`.sdd/workflow.log`** (que no esté en el `.gitignore`).
5. Recomendado: sembrá uno o dos bugs que una spec detecte (por ejemplo, un mensaje de error que no muestra la diferencia). Sin
   eso todo da `PASS` y no se ve ni el listado de bugs ni que el documentador deja afuera lo que falló. Hacelo después del
   paso `qa`: los tests unitarios siguen en verde y el E2E es quien los encuentra.
6. Hacé un ensayo en una **copia**: continuar el flujo (`/sdd-workflow continuá`) modifica el log, y el E2E modifica los datos del
   backend en memoria. Restaurá el log original y reiniciá el backend antes de la clase. El repo tiene que traer `npm run e2e:report`
   (o avisá de `npx playwright show-report`) y el `testDir: './e2e'`, con la carpeta `e2e/` creada.

## Notas

- `specs.md` es de la versión anterior del taller (criterios con ids `AC-xx`). Ningún agente de este kit lo usa.
- **Sin verificar con Claude Code:** `mcp__playwright__*` en el `tools:` del agente, la precarga de las skills del E2E, dónde
  guarda el MCP las capturas y la sintaxis de `${CLAUDE_SKILL_DIR}/../sdd-workflow/hooks/*` en los comandos. Los hooks sí se
  probaron con simulaciones. Conviene una corrida de prueba antes de dictar el taller.
