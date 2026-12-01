# Plantilla de delegación

Un agente **arranca sin memoria**: no ve tu conversación con la persona, solo ve el prompt
que le mandás y su propio archivo de rol. Por eso el prompt tiene siempre las mismas partes.
Es el control de **inputs**; el bloque `ESTADO:` del final es el control de **outputs**.

> **La primera línea es `Paso: <id>`.** Un mismo agente puede atender varios pasos (el analista hace
> `proposal` y `specs`), y el gate usa esa línea para saber de cuál se trata. Sin ella, bloquea.

## Plantilla

```
Paso: <id> — tu rol: <una línea>
Cambio: <name>  (carpeta openspec/changes/<name>/)

## Leé (rutas, no resúmenes)
- <ruta 1>
- <ruta 2>

## Producí
- <archivo o entregable>

## No toques
- <todo lo que no es tuyo, por ejemplo specs/ si sos el arquitecto>

## Esta vuelta
<Primera vez: "Es la primera ejecución del paso".>
<Si la persona pidió cambios: "Ronda N. La persona dijo, textualmente: «...»">

Terminá con tu bloque de reporte (ESTADO / ARCHIVOS / RESUMEN / PREGUNTAS).
```

Salen del `workflow.json`: **Leé** = `reads`, **Producí** = `writes`. **No toques** es todo lo demás.

## Ejemplo: el paso `proposal`

No hay un archivo previo que leer: el insumo es lo que el coordinador aclaró con la persona.

```
Paso: proposal — tu rol: escribir el proposal del cambio a partir del brief aclarado
Cambio: reporte-ventas  (carpeta openspec/changes/reporte-ventas/)

## Leé (rutas, no resúmenes)
- el brief aclarado, que está abajo (en "Esta vuelta")

## Producí
- openspec/changes/reporte-ventas/proposal.md, con su sección Capabilities

## No toques
- cualquier otro archivo

## Esta vuelta
Es la primera ejecución del paso. Brief aclarado:
- GET /ventas/resumen?anio=: total de ventas por mes; 400 si falta anio o no es un número.
- GET /ventas/resumen/exportar?anio=: el mismo resumen en CSV.
- Fuera de alcance: gráficos. Stack: el del proyecto.
- Capabilities acordadas con la persona: resumen-ventas y exportar-resumen-ventas.

Terminá con tu bloque de reporte (ESTADO / ARCHIVOS / RESUMEN / PREGUNTAS).
```

## Ejemplo: el paso `design`

```
Paso: design — tu rol: diseñar la solución técnica a partir de la spec aprobada
Cambio: contabilizar-asientos  (carpeta openspec/changes/contabilizar-asientos/)

## Leé (rutas, no resúmenes)
- openspec/changes/contabilizar-asientos/specs/
- el código existente del módulo contable (estructura y patrones)

## Producí
- openspec/changes/contabilizar-asientos/design.md
- openspec/changes/contabilizar-asientos/tasks.md

## No toques
- specs/ (ya están aprobadas) y cualquier archivo de código

## Esta vuelta
Es la primera ejecución del paso.

Terminá con tu bloque de reporte (ESTADO / ARCHIVOS / RESUMEN / PREGUNTAS).
```

## Ejemplo: una ronda de cambios

```
## Esta vuelta
Ronda 2. La persona dijo, textualmente: «Falta el caso en que el asiento ya está cerrado;
quiero que se rechace con un error y no que se ignore».
```

Pasale **las palabras de la persona**, no tu resumen: el matiz importa.

## Ejemplo: devolución de hallazgos al desarrollo

Un paso posterior (`qa`, `review` o `e2e`) encontró problemas y la persona los devolvió. Se lanza al agente de
desarrollo del área, que arranca sin memoria: hay que decirle **qué corregir y qué no tocar**.

```
Paso: frontend — tu rol: corregir los hallazgos que devolvió el paso e2e
Cambio: asientos  (carpeta openspec/changes/asientos/)

## Leé (rutas, no resúmenes)
- qa-reports/e2e-asientos-ui.md (sección Bugs: BUG-01 y BUG-02)
- openspec/changes/asientos/specs/, design.md y tasks.md

## Producí
- las correcciones en el código, con un test de regresión por cada hallazgo

## No toques
- specs/ y design.md, y todo lo que no sea el hallazgo

## Esta vuelta
Devolución 1. Hallazgos a corregir: BUG-01, BUG-02. La persona dijo, textualmente: «El mensaje de error tiene
que mostrar la diferencia; hoy dice solo que falló».

Terminá con tu bloque de reporte (ESTADO / ARCHIVOS / RESUMEN / PREGUNTAS).
```

En el `RESUMEN` el agente indica qué hallazgos corrigió y cuáles no, con el motivo.

## Ejemplo: una vuelta después de un `NEEDS-INPUT`

El agente devolvió preguntas en vez de suponer. El coordinador se las hizo a la persona y relanza **al mismo
agente, en el mismo paso**, con las respuestas. Como el agente arranca sin memoria, hay que decirle qué ya existe:

```
## Esta vuelta
Ronda 2. En la ronda anterior preguntaste:
1. ¿`nombre` vacío cuenta como faltante? → La persona respondió: «Sí, vacío o solo espacios da 400».
2. ¿Formato de la respuesta? → La persona respondió: «JSON: {"mensaje": "..."}».
Ya existe specs/saludo/spec.md de la ronda anterior: ajustalo con estas respuestas, no lo rehagas.
```
