---
name: sdd-bug-report
description: "Cómo convertir los scenarios en FAIL de un reporte E2E en un listado de bugs (BUG-01, BUG-02…), un bloque por bug, listo para pasar a un gestor de incidencias"
user-invocable: false
---

# Listado de bugs

**La tarea:** a partir de los scenarios en `FAIL` de un reporte E2E, escribir la sección `## Bugs` de ese mismo
reporte. No crea nada en Jira: **un bloque = un futuro issue**.

## Reglas

1. **Un bug por causa.** Si varios scenarios fallan por lo mismo, es un solo bug y listás los scenarios.
2. **Solo `FAIL` genera bug.** Un `PASS` nunca. Un `NO-EJECUTADO` tampoco, salvo que el motivo sea un defecto de la
   app (por ejemplo, el botón que pide la spec no existe): eso sí es un bug.
3. **Esperado** es el `THEN` de la spec, textual. **Actual** es lo observado, concreto: texto exacto, estado, URL.
4. Sin captura de evidencia no hay bug: repetí la prueba para obtenerla.
5. Ordená por severidad (críticos primero) y numerá `BUG-01`, `BUG-02`… dentro del reporte.
6. **Área:** a quién se le devuelve el bug para corregirlo. Desde el browser casi todo lo que se ve es `frontend`; ponelo
   `backend` solo si la evidencia lo muestra (por ejemplo, la respuesta de la API es la equivocada). Si no podés saberlo,
   `a determinar`: lo decide la persona.

## Formato

Abrí la sección con un resumen (`3 bugs: 1 crítico, 1 mayor, 1 menor`) y repetí este bloque por cada bug:

```
### BUG-01 · <síntoma en una línea>
- **Severidad:** CRÍTICO | MAYOR | MENOR | COSMÉTICO
- **Área:** frontend | backend | a determinar
- **Scenario:** <capability> › <Requirement> › <Scenario>
- **Pasos para reproducir:** 1. … 2. … 3. …
- **Esperado:** <THEN de la spec>
- **Actual:** <lo observado>
- **Evidencia:** qa-reports/evidence/<capability>/<scenario>.png · test: <archivo>:<nombre del test>
```

## Severidad

- **CRÍTICO:** la persona no puede completar su tarea principal.
- **MAYOR:** la funcionalidad está afectada, pero hay un rodeo.
- **MENOR:** funciona, con un comportamiento subóptimo (mensaje poco claro, dato mal formateado).
- **COSMÉTICO:** solo visual.

Sin `FAIL`, la sección igual existe: `Sin bugs: todos los scenarios ejecutados pasaron.`
