---
name: sdd-user-manual
description: "Cómo escribir una página del manual de usuario a partir de una spec de OpenSpec: plantilla de caso de uso, tono y qué dejar afuera"
user-invocable: false
---

# Página del manual de usuario

**La tarea:** convertir una capability de OpenSpec en una página de `docs/manual-usuario/<tarea>.md` que entienda
una persona usuaria, sin ninguna especificidad técnica.

## Una página por tarea del usuario

Una capability = una página, salvo que agrupe dos tareas distintas (ahí, una página por tarea). El título dice qué
quiere lograr la persona: **"Cómo registrar un asiento"**, nunca "Registro de asientos" ni "POST /asientos".
Si ya existe una página de esa tarea (por ejemplo, del manual que generó el workflow), actualizala en lugar de crear otra.

## De la spec a la página

| En la spec | En la página |
|------------|--------------|
| `GIVEN` de los scenarios | **Antes de empezar** |
| `WHEN` del scenario feliz | **Paso a paso** (numerado) |
| `THEN` del scenario feliz | **Qué vas a ver** |
| Scenarios de error | **Qué puede pasar** |
| Reglas del requisito que la persona debe conocer | **Tené en cuenta** (solo si hace falta) |

## Plantilla

```markdown
# Cómo <tarea del usuario>

<Para qué sirve, en una o dos oraciones de negocio.>

## Antes de empezar
- <lo que necesitás tener o saber>

## Paso a paso
1. <lo que hacés en pantalla>
2. …

![<qué muestra la captura>](img/<capability>/<scenario>.png)

## Qué vas a ver
<el resultado: el estado en que queda, el mensaje de éxito>

## Qué puede pasar
| Si… | Vas a ver… | Qué hacer |
|-----|------------|-----------|
| el asiento no cuadra | un mensaje con la diferencia entre debe y haber | corregí los importes y volvé a registrar |

<!-- Fuente: openspec/specs/<capability>/spec.md · Scenarios: <nombres> -->
```

El comentario final es la trazabilidad para quien mantiene el manual; la persona usuaria no lo ve en la página.

## Tono

- Segunda persona, español rioplatense ("hacé clic", "vas a ver"), frases cortas.
- **Sin jerga técnica:** nada de endpoints, códigos HTTP, JSON, tablas ni nombres de clases. Los estados que se ven
  en pantalla (`EN_USO`, `CERRADO`) sí van, explicados ("el asiento queda en uso: todavía se puede contabilizar").
- Los errores se explican en términos del negocio ("el asiento no cuadra: la suma del debe no coincide con la del
  haber"), no del sistema.
- Cada página se entiende sola.

## Evidencia

- Los pasos salen de lo que se vio en pantalla (reporte o captura), no de lo que la spec supone. Sin evidencia de UI,
  describí el flujo funcional y agregá una nota: *"Validar la redacción contra la pantalla real"*.
- Solo capturas de scenarios en `PASS`. Cómo se publican: skill `sdd-mkdocs`.

## Índice del manual

`docs/manual-usuario/index.md`: una línea por página, con su link y una frase de qué permite hacer.
