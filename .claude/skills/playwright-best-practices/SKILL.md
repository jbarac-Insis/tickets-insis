---
name: playwright-best-practices
description: Buenas prácticas para escribir tests Playwright robustos y mantenibles, aplicadas al módulo contable. Usar al escribir o revisar cualquier archivo .spec.ts para evitar selectores frágiles, waits hardcodeados y tests interdependientes.
license: MIT
compatibility: Requiere Playwright (@playwright/test) configurado en el proyecto.
metadata:
  author: taller-6
  version: "2.0"
---

Prácticas para que los tests E2E del módulo contable (registro de asientos, contabilización, consulta de asientos y saldos) sean confiables, legibles y fáciles de mantener, en vez de una fuente constante de falsos negativos.

## 1. Selectores: semánticos primero, CSS/XPath nunca

Preferir siempre, en este orden:

1. `page.getByRole('button', { name: 'Registrar asiento' })` — refleja cómo interactúa un usuario real y sobrevive a cambios de estilos/clases.
2. `page.getByLabel('Importe debe')` — para campos de formulario con label asociado.
3. `page.getByTestId('asiento-id')` — cuando no hay rol/label natural (ej. un badge de estado `EN_USO`/`CERRADO`), usando los `data-testid` que agrega `sdd-frontend-dev`.

Evitar `page.locator('.btn-primary')`, `page.locator('#form > div:nth-child(2) input')` o XPath: son selectores acoplados a la implementación visual, no al contrato con el usuario. Se rompen con cualquier refactor de estilos aunque el comportamiento no haya cambiado.

```typescript
// ❌ Frágil
await page.locator('.form-asiento > button.btn-success').click();

// ✅ Robusto
await page.getByRole('button', { name: 'Registrar asiento' }).click();
```

## 2. Nunca `waitForTimeout` — usar auto-wait y esperas explícitas de condición

Playwright reintenta automáticamente las aserciones (`expect(...).toBeVisible()`, `toHaveText()`, etc.) hasta que se cumplen o vence el timeout. No hace falta (ni conviene) esperar un tiempo fijo.

```typescript
// ❌ Flaky y lento: capaz 500ms alcanza, capaz no
await page.click('text=Contabilizar');
await page.waitForTimeout(1000);
await expect(page.getByText('CERRADO')).toBeVisible();

// ✅ Espera la condición real, ni un ms de más ni de menos
await page.getByRole('button', { name: 'Contabilizar' }).click();
await expect(page.getByText('CERRADO')).toBeVisible();
```

Cuando el resultado depende de una respuesta de red específica (ej. `POST /asientos/{id}/contabilizar`), usar `page.waitForResponse()` en vez de adivinar un delay:

```typescript
const [response] = await Promise.all([
  page.waitForResponse(resp => resp.url().includes('/contabilizar') && resp.status() === 200),
  page.getByRole('button', { name: 'Contabilizar' }).click(),
]);
```

## 3. Un test, un foco de aserción

Cada test debe verificar un único comportamiento — idealmente, un único scenario de la spec. Un test que registra un asiento, lo contabiliza y además valida el saldo del rubro mezcla tres scenarios distintos: si falla, no queda claro cuál de los tres se rompió.

```typescript
// ❌ Mezcla registro + contabilización + saldo en un solo test
test('flujo completo del asiento', async ({ page }) => { /* ... */ });

// ✅ Un test por scenario, con el nombre del scenario de la spec
test('Registrar un asiento cuadrado', async ({ page }) => { /* ... */ });
test('Contabilizar un asiento en uso', async ({ page }) => { /* ... */ });
test('Consultar el saldo de un rubro', async ({ page }) => { /* ... */ });
```

## 4. Cero interdependencia entre tests

Cada test arma su propio estado inicial — no debe asumir que un test anterior dejó un asiento creado. Playwright puede correr tests en paralelo o en cualquier orden; un test que depende de otro es una fuente garantizada de flakiness.

```typescript
// ❌ Asume que "debe existir un asiento con id 1" porque otro test lo creó antes
test('contabilizar asiento existente', async ({ page }) => {
  await page.goto('/asientos/1');
  // ...
});

// ✅ El test crea (o usa un fixture/seed conocido) su propio asiento
test('Contabilizar un asiento en uso', async ({ page, request }) => {
  const { id } = await crearAsientoDePrueba(request); // helper vía API, estado conocido
  await page.goto(`/asientos/${id}`);
  await page.getByRole('button', { name: 'Contabilizar' }).click();
  await expect(page.getByText('CERRADO')).toBeVisible();
});
```

Si el seed de datos es costoso, usar `test.beforeEach` para reconstruir el estado necesario, no reutilizar el resultado de un test hermano.

## 5. Nombrar tests por el scenario que verifican

El nombre del test es el nombre exacto del `#### Scenario:` de la spec de OpenSpec, para ubicar de inmediato qué está probando sin abrir el archivo. Si dos requisitos repiten un nombre, anteponer el del requisito.

```typescript
test('Asiento descuadrado', async ({ page }) => { ... });
```

Esto hace que el reporte HTML de Playwright (`npx playwright show-report`) sea legible como checklist de aceptación funcional, no como lista de nombres técnicos.

## 6. `baseURL` en la config, nunca orígenes hardcodeados

Configurar `use.baseURL` en `playwright.config.ts` y navegar siempre con rutas relativas:

```typescript
// playwright.config.ts
export default defineConfig({
  use: {
    baseURL: 'http://localhost:5173', // el frontend (puerto por defecto de Vite)
    // ...
  },
});
```

```typescript
// ❌ Hardcodea el origen dentro del test
await page.goto('http://localhost:5173/asientos/nuevo');

// ✅ Relativo a baseURL — el mismo test corre en local, CI o staging cambiando solo la config
await page.goto('/asientos/nuevo');
```

El `baseURL` es el del **frontend**. La API del backend es otro origen: para el setup de datos usar la URL `API:` del prompt (ver `playwright-generate-test`).

## 7. `test.step()` para tests con varios pasos lógicos

Cuando un test tiene varias fases (completar cabezal → agregar líneas de movimiento → enviar), envolver cada fase en `test.step()`. No cambia el comportamiento del test, pero el reporte HTML muestra cada paso por separado — mucho más rápido para ubicar en qué fase falló.

```typescript
test('Registrar un asiento cuadrado', async ({ page }) => {
  await test.step('completar cabezal del asiento', async () => {
    await page.getByLabel('Fecha').fill('2026-09-09');
    await page.getByLabel('Descripción').fill('Compra de insumos');
  });

  await test.step('agregar líneas de movimiento cuadradas', async () => {
    await page.getByLabel('Debe').fill('1000');
    await page.getByLabel('Haber').fill('1000');
  });

  await test.step('registrar y verificar éxito', async () => {
    await page.getByRole('button', { name: 'Registrar asiento' }).click();
    await expect(page.getByText('EN_USO')).toBeVisible();
  });
});
```

## 8. Resiliencia ante timing y flakiness: configurarla, no pelearla con código

En `playwright.config.ts`, dejar que la configuración absorba la variabilidad inherente a E2E en vez de agregar waits manuales en cada test. La config la define el setup del proyecto: si falta algo de esto, reportalo; no la modifiques desde un test.

```typescript
export default defineConfig({
  retries: 1,                          // reintenta una vez antes de marcar como fallo real
  use: {
    trace: 'on-first-retry',           // trace completo solo cuando algo falló y se reintentó
    video: 'retain-on-failure',        // video solo de los tests que fallaron (no infla el reporte)
    screenshot: 'only-on-failure',
    actionTimeout: 10000,
  },
});
```

- `retries: 1` distingue un fallo real (falla también en el reintento) de un timing puntual (pasa al reintentar) — pero si un test necesita reintento seguido para pasar, es una señal de que tiene una carrera de estado real que hay que resolver, no esconder subiendo `retries`.
- `trace: 'on-first-retry'` da la traza completa (DOM, red, consola) del momento del fallo sin pagar el costo de tracing en cada corrida verde.
- `video: 'retain-on-failure'` da evidencia visual reproducible para documentar un bug sin tener que reproducirlo a mano.

## Checklist rápido antes de dar un test por terminado

- [ ] ¿Usa `getByRole`/`getByLabel`/`getByTestId` en vez de CSS/XPath?
- [ ] ¿Cero `waitForTimeout`?
- [ ] ¿Prueba un solo scenario?
- [ ] ¿Puede correr solo, en cualquier orden, sin depender de otro test?
- [ ] ¿El nombre es el del scenario de la spec que verifica?
- [ ] ¿Navega con rutas relativas a `baseURL`?
