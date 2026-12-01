---
name: sdd-spec-change
description: "Ciclo de vida de un cambio en OpenSpec: crearlo, listarlo, consultar el estado de sus artefactos y archivarlo"
user-invocable: false
---

# Ciclo de vida de un cambio

**La tarea:** crear, consultar y archivar un cambio. Es lo que hace el coordinador; los workers no
la usan.

| Qué | Comando | Qué devuelve |
|-----|---------|--------------|
| **Crear** | `openspec new change "<name>"` | Crea `openspec/changes/<name>/` (nombre en kebab-case) |
| **Listar** | `openspec list --json` | `changes[]` con `name`, `completedTasks`, `totalTasks` y `status` |
| **Estado de los artefactos** | `openspec status --change "<name>" --json` | `artifacts[]` con `id` y `status` (`blocked`, `ready` o `done`) |
| **Archivar** | `openspec archive "<name>" -y` | Mueve el cambio a `openspec/changes/archive/` y mergea las delta specs en `openspec/specs/` |

## Reglas

- **Archivar solo con la aprobación final de la persona.** El flag `-y` salta la confirmación del CLI,
  porque la persona ya aprobó en el chat.
- El estado de los **artefactos** (qué archivos existen) lo da OpenSpec; el estado del **workflow**
  (en qué paso vamos) sale del log, no de acá.
