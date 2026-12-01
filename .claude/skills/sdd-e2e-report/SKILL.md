---
name: sdd-e2e-report
description: "Cómo escribir el reporte E2E de una capability (qa-reports/e2e-<capability>.md): resultado por scenario, veredicto, evidencia y bugs"
user-invocable: false
---

# Reporte E2E

**La tarea:** dejar en `qa-reports/e2e-<capability>.md` el resultado de probar una capability, con un resultado
por cada `#### Scenario:` de su spec.

## Resultado por scenario

- `PASS`: se ejecutó y cumple el `THEN` de la spec.
- `FAIL`: se ejecutó y el `THEN` no se cumple.
- `NO-EJECUTADO`: no se pudo ejecutar. Va siempre con el motivo (capability sin UI, un dato de prueba que no se
  pudo preparar, la app caída). No pruebes la API directo para "compensar" la falta de UI.

`NO-EJECUTADO` no cuenta como `PASS`. **Veredicto:** `PASS` solo si todos los scenarios están en `PASS`; si no, `FAIL`.
Nunca un `PASS` con asterisco.

## Evidencia

Una captura por scenario en `qa-reports/evidence/<capability>/<scenario-en-kebab-case>.png`. Verificá que el
archivo exista en esa ruta (si el MCP lo guardó en otro lado, movelo) y citá la ruta completa en la tabla.

## Plantilla

```markdown
# E2E — <capability>
Spec: <ruta de la spec> · App: <URL> · Fecha: <AAAA-MM-DD>

**Veredicto: PASS | FAIL** — X de Y scenarios en PASS

## Requirement: <nombre exacto del requirement> — `<testDir>/<capability>/NN-<requirement>.spec.ts`

| Scenario | Resultado | Test | Evidencia |
|----------|-----------|------|-----------|
| <nombre exacto del scenario> | PASS | <archivo>:<título del test> | qa-reports/evidence/<capability>/<scenario>.png |

(una sección `## Requirement:` por cada `### Requirement:` de la spec, con la tabla de sus scenarios)

## Detalle de los que no pasaron
Por cada `FAIL` o `NO-EJECUTADO`: qué pedía la spec y qué se vio, o por qué no se pudo ejecutar.

## Bugs
La sección la arma la skill `sdd-bug-report`.
```

## Reglas

- Una fila por cada scenario de la spec, aunque no se haya podido ejecutar: contá los `#### Scenario:` y que el
  total coincida con Y. Los scenarios van agrupados bajo su requirement, en el orden de la spec.
- Si el alcance fue un solo scenario y el reporte ya existe, actualizá solo esa fila y conservá las demás.
  Si no existe, la tabla lleva solo ese scenario y el veredicto aclara `alcance parcial`.
