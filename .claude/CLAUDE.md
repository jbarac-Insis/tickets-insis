# SDD (Spec-Driven Development) — Instrucciones del proyecto

Este proyecto usa **Spec-Driven Development** con OpenSpec. El ciclo lo coordina la skill
`/sdd-workflow`, que delega cada paso en un agente especializado y pide **aprobación humana
después de cada uno**.

## Cómo arrancar

```
/sdd-workflow <brief o ruta a un archivo>   # pedido nuevo
/sdd-workflow status                        # en qué paso estamos
/sdd-workflow continuá                      # retomar donde quedó
```

## Reglas

1. **Specs primero**: no se implementa código sin las specs (`specs/`) aprobadas.
2. **Cambios atómicos**: un cambio de OpenSpec = una feature, fix o mejora.
3. **Orden de los artefactos**: `proposal → specs → design → tasks → implementación → QA → review → E2E → docs`.
4. **Diff mínimo**: solo lo que pide la spec; sin refactors "de paso".
5. **Los agentes no hablan con la persona**: le devuelven su reporte al coordinador.

## OpenSpec

Los comandos de OpenSpec **no se llaman directamente**: viven en tres skills (`.claude/skills/`) que usan
el coordinador y los agentes.

| Skill | Tarea |
|-------|-------|
| `sdd-spec-change` | Crear, listar, consultar el estado y archivar un cambio |
| `sdd-spec-artifact` | Producir un artefacto (`specs`, `design`, `tasks`) |
| `sdd-spec-verify` | Validar un cambio |

Los artefactos viven en `openspec/changes/<name>/` (`proposal.md`, `specs/`, `design.md`, `tasks.md`). Las specs van en `specs/<capability>/spec.md`, una por capability.

## Testing E2E y manual de usuario

- **E2E** (paso `e2e`): el agente `sdd-e2e-tester` prueba en el browser **solo la interfaz**: las capabilities con
  pantallas, a partir de sus specs. No prueba el backend ni la API (eso lo cubre `qa`). Los tests quedan en
  `e2e/<capability>/`, un archivo por cada requirement de la spec, y el reporte en `qa-reports/e2e-<capability>.md`. Playwright ya viene configurado en la raíz: solo falta `npm install`.
- **Manual de usuario** (paso `docs`): `sdd-documentation-writer` escribe en `docs/manual-usuario/` solo lo que quedó en
  `PASS`. El sitio es MkDocs (`mkdocs.yml` en la raíz, sin `nav`). El build es opcional.
- **Un cambio no se archiva sin E2E ni manual**, salvo que no tenga interfaz (`frontend` salteado).
- Cada paso se puede correr suelto con `/sdd-e2e <capability> [scenario]` y `/sdd-manual [capability]`; cierran su paso
  con tu aprobación, igual que `/sdd-workflow`.
- **Hallazgos:** los de `qa`, `review` y `e2e` pueden **volver al desarrollo** (`backend` o `frontend`, según su área). Lo que
  depende del paso corregido queda desactualizado y se revalida antes de cerrar. Ver `skills/sdd-workflow/findings.md`.
- Requieren Playwright y el MCP de Playwright (server `playwright` en `.mcp.json`) configurados (ver el README del kit).

## Convenciones de código

- **Backend:** Kotlin + Spring Boot + PostgreSQL. Tests con JUnit 5 y MockK junto al código (`src/test/kotlin/`). Cobertura con JaCoCo: **≥ 80 %** de líneas (`./mvnw clean verify`).
- **Frontend:** React + TypeScript. Tests de componente. Cobertura **≥ 70 %** (`npm test -- --coverage`).
- **E2E:** Playwright, con `testDir: 'e2e'` en `playwright.config.ts`. No forman parte de la suite de cobertura.
- Seguí las convenciones que ya existen en el proyecto (paquetes, nombres, estilo).
- Commits semánticos: `feat:`, `fix:`, `docs:`, `test:`, `refactor:`.
