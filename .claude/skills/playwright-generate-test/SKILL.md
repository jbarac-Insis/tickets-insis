---
name: playwright-generate-test
description: Convertir un scenario de una spec de OpenSpec (o un flujo relevado con playwright-explore-website) en un test .spec.ts ejecutable. Usar al formalizar tests E2E de una capability para regresión automatizada en CI.
license: MIT
compatibility: Requiere Playwright (@playwright/test) configurado en el proyecto (playwright.config.ts).
metadata:
  author: taller-6
  version: "2.0"
---

Esta skill traduce un scenario Given/When/Then de una spec de OpenSpec en un test Playwright ejecutable, uno a uno, sin perder trazabilidad entre la spec y el código de test.

Los scenarios tienen este formato en `specs/<capability>/spec.md`:

```
#### Scenario: <nombre>
- **GIVEN** <precondición>
- **WHEN** <acción>
- **THEN** <resultado esperado>
```

## Regla base

**Un test por scenario.** No agrupar varios scenarios en un mismo `test(...)` aunque sean del mismo formulario: cada uno se prueba y falla de forma independiente (ver `playwright-best-practices`).

## Convención de nombres y ubicación

- **Archivo**: uno por cada `### Requirement:` de la spec, en `<testDir>/<capability>/NN-<requirement>.spec.ts`. `<capability>` es el nombre de la carpeta de la spec; `NN` es la posición del requirement en la spec (dos dígitos) y `<requirement>` su nombre en kebab-case, sin tildes (`e2e/registro-asientos/02-el-asiento-debe-cuadrar.spec.ts`). El `testDir` es el de `playwright.config.ts`. Los archivos comparten el backend y corren en orden alfabético: el prefijo `NN` fija ese orden.
- **Agrupación**: `test.describe('<nombre exacto del requirement>', () => { ... })` con los tests de los scenarios de ese requirement.
- **Nombre del test**: el nombre exacto del scenario (`Asiento descuadrado`). Si dos requisitos repiten un nombre, anteponer el del requisito. Las specs de OpenSpec no tienen ids: el nombre es la trazabilidad.

## Traducción Given / When / Then → código

| Parte del scenario | Se traduce a |
|--------------------|--------------|
| **GIVEN** (estado inicial) | `test.beforeEach` o el arranque del test: navegación (`page.goto`) + setup de datos necesario (crear un asiento previo por API si hace falta) |
| **WHEN** (acción del usuario) | Interacciones: `page.getByRole(...).click()`, `page.getByLabel(...).fill(...)` |
| **THEN** (resultado esperado) | Aserciones: `expect(page.getByText(...)).toBeVisible()`, `expect(page.getByRole('status')).toHaveText(...)` |

## Ejemplo completo: de un scenario a un test ejecutable

**Scenario** (en `openspec/specs/registro-asientos/spec.md`):

```
#### Scenario: Asiento descuadrado
- **GIVEN** un cabezal con una línea de debe 1000 y otra de haber 800
- **WHEN** el usuario intenta registrar el asiento
- **THEN** se informa que no cuadra, con la diferencia exacta (200), y el asiento no se crea
```

**Antes** (lo que se relevó explorando la app con `playwright-explore-website`; los nombres reales salen de ahí):
- Formulario en `/asientos/nuevo` con labels `Fecha`, `Descripción`, `Debe`, `Haber`.
- Botón con nombre accesible `Registrar asiento`.
- Al enviar un asiento descuadrado, aparece un texto de error dentro de un elemento con rol `alert`.

**Después** (`e2e/registro-asientos/02-el-asiento-debe-cuadrar.spec.ts`, el archivo del requirement «El asiento debe cuadrar»):

```typescript
import { test, expect } from '@playwright/test';

test.describe('El asiento debe cuadrar', () => {

  test('Asiento descuadrado', async ({ page }) => {
    // Given: cabezal con debe 1000 y haber 800 (descuadrado en 200)
    await page.goto('/asientos/nuevo');
    await page.getByLabel('Fecha').fill('2026-09-09');
    await page.getByLabel('Descripción').fill('Asiento de prueba descuadrado');
    await page.getByLabel('Debe').fill('1000');
    await page.getByLabel('Haber').fill('800');

    // When: intento registrar
    await page.getByRole('button', { name: 'Registrar asiento' }).click();

    // Then: error con la diferencia exacta, y no se crea el asiento
    const error = page.getByRole('alert');
    await expect(error).toBeVisible();
    await expect(error).toContainText('200');
    await expect(page).toHaveURL(/\/asientos\/nuevo/); // seguimos en el form, no navegó a un asiento creado
  });

});
```

Notar en el ejemplo:
- El nombre del test es el del scenario: trazabilidad directa a la spec.
- Los comentarios `// Given / // When / // Then` no son obligatorios, pero mantienen explícita la correspondencia mientras el archivo crece.
- La aserción del Then verifica exactamente lo que pide la spec (la diferencia `200`, no solo "aparece un error genérico"): un test que solo chequea `toBeVisible()` deja pasar un bug donde el mensaje no incluye el monto.
- Se verifica también la mitad negativa del Then ("no se crea el asiento") con `toHaveURL`.

## Cuándo usar `test.step()`

Si el Given requiere varios pasos de setup (por ejemplo, crear un asiento `EN_USO` primero para probar la contabilización), envolverlo en su propio `test.step('dado un asiento en uso', ...)` en vez de mezclarlo sin marcar con el When/Then del scenario bajo prueba (ver `playwright-best-practices`).

## Setup de datos que no es parte del scenario bajo prueba

Cuando el Given depende de un estado que no es el foco del test (por ejemplo, contabilizar necesita que el asiento ya exista), crearlo **por API** en vez de navegar la UI paso a paso: así el test no falla en cascada si el formulario de registro tiene un bug, y queda más rápido y enfocado.

La API **no** está en el `baseURL` del frontend: usá la URL `API:` del prompt, y armá el payload según el contrato (`design.md` del cambio o el Swagger del backend).

```typescript
const API = process.env.API_URL ?? 'http://localhost:8080'; // la URL `API:` del prompt

test('Contabilizar un asiento en uso', async ({ page, request }) => {
  const res = await request.post(`${API}/asientos`, { data: asientoCuadradoDePrueba() });
  const { id } = await res.json();

  await page.goto(`/asientos/${id}`);
  await page.getByRole('button', { name: 'Contabilizar' }).click();
  await page.getByRole('button', { name: 'Confirmar' }).click(); // si hay modal de confirmación

  await expect(page.getByText('CERRADO')).toBeVisible();
});
```

## Checklist antes de dar el `.spec.ts` por terminado

- [ ] ¿Hay un test por cada scenario de la spec, no un test combinado?
- [ ] ¿El nombre de cada test es el del scenario?
- [ ] ¿Las aserciones del Then verifican el contenido específico que pide la spec (montos, estados, mensajes), no solo "algo apareció"?
- [ ] ¿El Given usa la vía más directa (API, contra la URL `API:`) para el setup que no es el foco del test?
- [ ] ¿Hay un archivo por cada requirement, en `<testDir>/<capability>/NN-<requirement>.spec.ts`, con `test.describe` del requirement?
- [ ] ¿Cada scenario está en el archivo de su requirement y el orden de los archivos respeta los datos que comparten?
