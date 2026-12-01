---
name: sdd-spec-verify
description: "Cómo validar un cambio con OpenSpec e interpretar el resultado"
user-invocable: false
---

# Validar un cambio

**La tarea:** comprobar que los artefactos de un cambio son válidos para OpenSpec (estructura de las
specs y de sus deltas).

## Pasos

1. **Validá:**
   ```bash
   openspec validate "<name>" --type change --json
   ```
   `--type change` evita la ambigüedad con una spec que se llame igual.
2. **Leé el JSON:**
   - `items[0].valid`: `true` o `false`.
   - `items[0].issues[]`: cada problema trae `level` (`ERROR`, `WARNING`…), `path` y `message`.
   - `summary.totals`: cuántos pasaron y cuántos fallaron.
3. **Reportá** el resultado: válido o inválido y, si es inválido, cada issue con su nivel y su mensaje.
   No los corrijas vos: reportalos.
4. Si necesitás saber qué artefactos existen: `openspec status --change "<name>" --json`.

## Qué NO verifica

Esto valida la **estructura** de la spec. No comprueba que el código la cumpla: eso es el trabajo de
verificar cada scenario contra tests.
