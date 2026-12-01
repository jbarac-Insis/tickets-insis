---
name: sdd-spec-artifact
description: "Cómo producir un artefacto de la spec de un cambio (proposal, specs, design o tasks) con OpenSpec: pedir las instrucciones, escribirlo donde corresponde y confirmar que quedó listo"
user-invocable: false
---

# Producir un artefacto de la spec

**La tarea:** crear UN artefacto de un cambio (`proposal`, `specs`, `design` o `tasks`).

Todo lo que depende de OpenSpec está acá. El agente que usa esta skill no necesita conocer el CLI.

## Pasos

1. **Pedí las instrucciones** del artefacto:
   ```bash
   openspec instructions <artefacto> --change "<name>" --json
   ```
2. **Leé el JSON.** Los campos que importan:
   - `template`: la estructura que tenés que seguir.
   - `instruction`: la guía de qué debe contener.
   - `outputPath`: dónde escribir, relativo a `changeDir`. **No supongas la ruta: la da OpenSpec.**
     Si es un patrón (por ejemplo `specs/**/*.md`), escribí un archivo por capability
     (`specs/<capability>/spec.md`).
   - `dependencies`: los artefactos previos. Leé cada `path` (relativo a `changeDir`) antes de escribir.
3. **Escribí** el artefacto siguiendo el `template`. No copies al archivo el texto de `instruction`
   ni los comentarios de guía del `template`: reemplazalos por el contenido.
4. **Confirmá** que quedó listo:
   ```bash
   openspec status --change "<name>" --json
   ```
   El artefacto tiene que figurar con `"status": "done"` (los estados son `blocked`, `ready` y `done`).

## Cómo se encadenan

`proposal` → `specs` y `design` → `tasks`. La sección **Capabilities** del `proposal` es el contrato con
las specs: cada capability que lista se convierte en un `specs/<capability>/spec.md`. Por eso el nombre de
una capability se define en el proposal y las specs lo respetan.

## Si algo falla

Si un comando da error o el JSON no trae `template` y `outputPath`, **no inventes la estructura**:
reportá `BLOCKED` con el mensaje de error.
