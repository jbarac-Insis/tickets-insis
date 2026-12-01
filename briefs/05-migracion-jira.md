Quiero implementar la importación de los datos del Jira de Insis de Tickets Insis.

Las especificaciones de este cambio ya están escritas en `openspec/changes/migracion-jira/` (proposal.md y specs/). En los pasos `proposal` y `specs`, revisalas contra este brief, validalas con `npx openspec validate migracion-jira --strict` y corregí solo lo necesario, sin reescribirlas. Las reglas del proyecto están en `CLAUDE.md`.

Funcionalidades:
1. Importación en línea desde Jira Cloud (correo y token de API) o desde archivos JSON/JSONL.
2. Conservación de claves, numeración, personas, flujos, tipos, campos personalizados, comentarios, horas, vínculos, historial y adjuntos opcionales.
3. Conversión de ADF a Markdown.
4. Importación repetible e incremental (`--since`), con registro de ejecuciones visible en Configuración → Importaciones.

Reglas de negocio:
- `CT-2334` sigue siendo `CT-2334`; el próximo número es el máximo importado más uno.
- Las personas se vinculan por correo; las importadas quedan sin contraseña.
- Volver a importar no duplica nada.

Errores a manejar:
- Credenciales rechazadas por Jira → mensaje claro y sin cambios en la base.
- 429 o 5xx → reintentos con espera creciente respetando `Retry-After`; si persiste, se registra y se sigue con los demás.
- Clave ocupada por un ticket local → no se pisa; conflicto registrado.

Fuera de alcance: Jira Server/Data Center, sincronización continua, tableros, sprints, filtros y automatizaciones de Jira, Docker y docker-compose.

Stack: el Stack Convencional Chaná descrito en `CLAUDE.md` (Kotlin + Spring Boot 4.x en el puerto 8081, React + TypeScript + Vite en el 5173, PostgreSQL 16 local). Desarrollo en Windows sin Docker; despliegue en Linux con Java 21 y PostgreSQL 16 según la spec `despliegue`.

Estado actual: Los cambios 1 a 4 están implementados y archivados. El token de API de Jira nunca se guarda.
