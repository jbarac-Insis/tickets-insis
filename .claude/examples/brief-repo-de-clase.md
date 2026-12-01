# Brief del repo de clase — Asientos contables (H2, backend + frontend)

Pasá este texto (o la ruta del archivo) después de `/sdd-workflow`:

```
/sdd-workflow ia-tools/examples/brief-repo-de-clase.md
```

---

Aplicación web simplificada del módulo contable: una persona **ve los asientos ya cargados** y **registra uno nuevo**. La
base de datos es **H2 en memoria**, con datos de ejemplo que se cargan al iniciar: al reiniciar el backend, todo vuelve al
estado inicial. Se hace **backend y frontend** (los dos pasos se ejecutan).

## Qué es un asiento

- Un **cabezal**: fecha y descripción.
- Dos o más **movimientos**: cada uno sobre un **rubro**, con **tipo** (Debe o Haber) e **importe** mayor que cero.
- Un **estado**: `EN_USO` al registrarlo; `CERRADO` cuando se **contabiliza**.
- Un asiento **cuadra** cuando la suma del debe es igual a la suma del haber.

## Capabilities

Dos, con estos nombres (kebab-case) para que las specs queden ordenadas:

- `asientos-api`: el backend, escrito en términos de la API.
- `asientos-ui`: el frontend, escrito en términos de lo que la persona ve y hace en pantalla. **Sus scenarios son los
  que se prueban en el browser**, así que cada uno tiene que poder comprobarse mirando la pantalla.

## Reglas de negocio

- Un asiento tiene como mínimo **dos movimientos**.
- Un asiento **descuadrado** no se registra: error con la **diferencia** entre el debe y el haber.
- Todos los movimientos son sobre un rubro **que existe**, con importe **mayor que cero**.
- Contabilizar pasa un asiento de `EN_USO` a `CERRADO`. Es **irreversible**.
- **Contabilizar un asiento que ya está `CERRADO`** es un error.
- Consultar o contabilizar un asiento **inexistente** es un error.
- Contabilizar en este cambio **solo cambia el estado**: no se calculan saldos.

## Backend

Kotlin + Spring Boot 3.2, Maven (con wrapper), Spring Data JPA y **H2 en memoria**. Arranca con `./mvnw spring-boot:run` en
el puerto **8080**, sin Docker ni servicios externos. Habilitar CORS para el frontend (`http://localhost:5173`).

| Endpoint | Qué hace | Errores |
|----------|----------|---------|
| `GET /asientos` | Lista los asientos: id, fecha, descripción, estado y total | — |
| `GET /asientos/{id}` | Un asiento con sus movimientos (rubro, tipo, importe) y su estado | 404 si no existe |
| `POST /asientos` | Registra un asiento; queda `EN_USO` y responde 201 con el asiento creado | 422 si no cuadra (con el campo `diferencia`), si tiene menos de dos movimientos, o si un rubro no existe o un importe no es mayor que cero |
| `POST /asientos/{id}/contabilizar` | Pasa el asiento a `CERRADO` | 404 si no existe; 409 si ya está `CERRADO` |
| `GET /rubros` | Lista los rubros (código y nombre) para elegir al cargar un movimiento | — |
| `GET /health` | Health check | — |

- Los errores responden un JSON con el campo `mensaje` en español.
- Los importes son decimales con dos cifras; las fechas, `AAAA-MM-DD`.
- Swagger UI en `/swagger-ui.html` documentando todo.

## Datos de ejemplo (se cargan al iniciar)

**Rubros:** `1.1.01` Caja · `1.1.02` Bancos · `2.1.01` Proveedores · `4.1.01` Ventas · `5.1.01` Gastos de oficina

**Asientos** (los ids empiezan en 1; el siguiente que se registre es el 5):

| Id | Fecha | Descripción | Estado | Movimientos |
|----|-------|-------------|--------|-------------|
| 1 | 2026-09-01 | Venta de contado | `CERRADO` | Caja, Debe 1000 · Ventas, Haber 1000 |
| 2 | 2026-09-02 | Compra de insumos de oficina | `CERRADO` | Gastos de oficina, Debe 500 · Caja, Haber 500 |
| 3 | 2026-09-03 | Pago a proveedor | `EN_USO` | Proveedores, Debe 800 · Bancos, Haber 800 |
| 4 | 2026-09-04 | Cobro de servicio | `EN_USO` | Bancos, Debe 1200 · Ventas, Haber 1200 |

## Frontend

React 18 + TypeScript con Vite. Arranca con `npm run dev` en el puerto **5173** y consume el backend en `http://localhost:8080`.
Tests de componente con **Vitest + React Testing Library** (`npm test -- --coverage`).

Tres pantallas, con accesibilidad (HTML semántico, labels asociados a cada campo, roles ARIA) y `data-testid` en los elementos
que no tienen un rol claro:

**1. Listado de asientos** (`/asientos`, también la portada)
- Tabla con Id, Fecha, Descripción, Estado y Total, con los datos cargados.
- Cada fila lleva al detalle del asiento. Un botón **"Nuevo asiento"** lleva al alta.

**2. Alta de asiento** (`/asientos/nuevo`)
- Campos **"Fecha"** (con la fecha de hoy por defecto) y **"Descripción"**.
- Arranca con **dos movimientos**. Cada uno tiene **"Rubro del movimiento N"** (lista de rubros), **"Tipo del movimiento N"**
  (Debe o Haber) e **"Importe del movimiento N"**. El botón **"Agregar movimiento"** suma otro.
- Botón **"Registrar asiento"**. Si sale bien, lleva al detalle del asiento nuevo y muestra **"Asiento registrado"**.
- Errores, en un mensaje con rol `alert`:
  - No cuadra: **"El asiento no cuadra: diferencia de {diferencia}"**.
  - Menos de dos movimientos: **"Un asiento necesita al menos dos movimientos"**.
- Mientras se envía, el botón queda deshabilitado.

**3. Detalle de asiento** (`/asientos/{id}`)
- Muestra fecha, descripción, **estado** (`EN_USO` o `CERRADO`) y la tabla de movimientos con el total del debe y del haber.
- Si el asiento está `EN_USO`, hay un botón **"Contabilizar"** que pide confirmación (**"Confirmar"** / **"Cancelar"**) porque es
  irreversible. Al confirmar, muestra **"Asiento contabilizado"** y el estado pasa a `CERRADO`.
- Si el asiento está `CERRADO`, **no se ofrece contabilizarlo**. Si por cualquier motivo el backend responde 409, se muestra
  **"El asiento ya está contabilizado"**.
- Si el asiento no existe: **"Asiento no encontrado"**.

## Fuera de alcance

Autenticación, edición o eliminación de asientos, saldos y mayor contable, filtros y paginación del listado, persistencia entre
reinicios, internacionalización.

## Calidad

- Backend: tests con JUnit 5 y MockK junto al código; cobertura **≥ 80 %** con JaCoCo (`./mvnw clean verify`).
- Frontend: tests de componente; cobertura **≥ 70 %**.
