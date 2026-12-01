---
name: playwright-explore-website
description: Explorar de forma interactiva la app corriendo con el MCP de Playwright antes de escribir tests, para mapear cada scenario de una spec de OpenSpec a la UI real y detectar data-testid faltantes. Usar antes de playwright-generate-test, cuando la capability aún no tiene tests o la app cambió desde la última exploración.
license: MIT
compatibility: Requiere las tools de browser del MCP de Playwright (mcp__playwright__browser_*) disponibles.
metadata:
  author: taller-6
  version: "2.0"
---

Esta skill opera el modo "recorré la app y decime qué encontrás" del MCP de Playwright: en vez de escribir un test a ciegas contra una spec, primero navegás la aplicación como lo haría un usuario, para confirmar qué existe realmente en la UI antes de formalizar tests con `playwright-generate-test`.

El insumo son los scenarios de la spec de la capability: `openspec/specs/<capability>/spec.md`, o `openspec/changes/<name>/specs/<capability>/spec.md` si el cambio sigue en curso.

## Cuándo usar esta skill

- Antes de escribir el primer test de una capability, o de los scenarios que todavía no tienen test.
- Cuando un scenario describe una acción pero no está claro cómo se expresa en la UI real (¿qué label tiene el campo?, ¿hay un modal de confirmación al contabilizar?).
- Cuando un test existente empezó a fallar y no se sabe si cambió la spec, la implementación, o ambas.

## Precondición

Si las tools `mcp__playwright__browser_*` (MCP de Playwright) no están disponibles, detenerse y avisar (`BLOCKED`): no adivinar el markup de memoria.

## Proceso

### 1. Navegar a la URL base

Abrir la aplicación con el MCP: la URL `App:` del prompt o, si no hay, el `baseURL` de `playwright.config.ts`. Confirmar que carga sin errores de consola antes de seguir.

### 2. Inspeccionar el árbol de accesibilidad, no el HTML crudo

Pedirle al MCP el snapshot de accesibilidad de la página (roles, labels, texto visible) en vez de parsear el DOM crudo. Es exactamente lo que después se usa como selector en los tests (`getByRole`, `getByLabel`), así que explorar por ese mismo árbol evita descubrir tarde que "el botón no tiene un accessible name utilizable".

Para cada pantalla involucrada, relevar:
- **Formularios**: campos y sus labels, tipo de input, validaciones visibles (mensajes de error inline).
- **Botones y acciones**: nombre accesible de cada botón y si hay confirmaciones intermedias (por ejemplo, un modal antes de contabilizar).
- **Estados y feedback**: cómo se muestra un estado de carga, un mensaje de éxito, un mensaje de error, el badge de estado (`EN_USO` / `CERRADO`).
- **Navegación**: cómo se llega a cada flujo desde la pantalla principal (rutas, links, tabs).

### 3. Relevar `data-testid`

Revisar si los elementos relevantes (sobre todo los que no tienen un rol/label semántico claro, como un badge de estado o un id generado) tienen `data-testid`. Documentar:
- Qué `data-testid` existen y en qué elemento.
- Qué elementos **deberían** tenerlo y no lo tienen: se reporta para `sdd-frontend-dev`, no se resuelve con un selector CSS frágil como parche.

### 4. Mapear lo encontrado contra los scenarios

Leer la spec y, para cada `#### Scenario:`, anotar:

| Scenario | ¿Flujo de UI encontrado? | Selector candidato | Observación |
|----------|-------------------------|---------------------|-------------|
| Registrar un asiento cuadrado | Sí — formulario en `/asientos/nuevo` | `getByRole('button', {name:'Registrar asiento'})` | OK |
| Asiento descuadrado | Sí | — | El mensaje de error no muestra la diferencia que pide el `THEN` — posible bug, no falta de UI |
| Contabilizar un asiento ya cerrado | No pude llegar al estado `CERRADO` desde la UI | — | Preparar el estado por API (ver `playwright-generate-test`) |

### 5. Producir un resumen de hallazgos

Antes de pasar a `playwright-generate-test`, un resumen corto con tres secciones:

- **Flujos que existen y están cubribles**: scenarios con selector confirmado, listos para formalizar como test.
- **Faltantes o bloqueantes**: `data-testid` ausentes, flujos que no se pudieron alcanzar por falta de datos, scenarios sin equivalente visible en la UI.
- **Cosas que se ven frágiles**: formularios sin labels asociados, botones sin nombre accesible claro, mensajes de error genéricos que no reflejan el detalle que pide la spec.

Este resumen es el input directo de `playwright-generate-test` y, cuando corresponde, de un bug en el reporte (skill `sdd-bug-report`). Un `data-testid` faltante es un hallazgo para `sdd-frontend-dev`, no necesariamente un bug de negocio.
