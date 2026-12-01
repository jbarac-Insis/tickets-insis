Quiero implementar la búsqueda con JQL, los filtros guardados y los tableros de Tickets Insis.

Las especificaciones de este cambio ya están escritas en `openspec/changes/busqueda-y-tableros/` (proposal.md y specs/). En los pasos `proposal` y `specs`, revisalas contra este brief, validalas con `npx openspec validate busqueda-y-tableros --strict` y corregí solo lo necesario, sin reescribirlas. Las reglas del proyecto están en `CLAUDE.md`.

Funcionalidades:
1. Intérprete del subconjunto de JQL que usan los artefactos de Insis (campos, operadores, fechas relativas, funciones, texto, campos personalizados).
2. Orden y paginación por posición y por `nextPageToken`.
3. Filtros guardados (personales o compartidos) y exportación a CSV.
4. Interfaz: indicadores en el inicio, Mis tickets, Buscar (básico y avanzado), tablero kanban por proyecto.

Reglas de negocio:
- Sin ORDER BY, el orden es `created DESC`.
- `currentUser()` es quien consulta; la semana empieza el lunes.
- El CSV usa `;` y UTF-8 con BOM para Excel en español.

Errores a manejar:
- Sintaxis inválida, campo inexistente o `WAS`/`CHANGED` → 400 con mensaje claro.
- Persona u opción inexistente en la consulta → resultado vacío, sin error.
- Falla al mover una tarjeta en el tablero → la tarjeta vuelve a su columna con aviso.

Fuera de alcance: operadores históricos, sprints, versiones, tableros scrum, suscripciones a filtros, Docker y docker-compose.

Stack: el Stack Convencional Chaná descrito en `CLAUDE.md` (Kotlin + Spring Boot 4.x en el puerto 8081, React + TypeScript + Vite en el 5173, PostgreSQL 16 local). Desarrollo en Windows sin Docker; despliegue en Linux con Java 21 y PostgreSQL 16 según la spec `despliegue`.

Estado actual: Los cambios `nucleo-tickets` y `actividad-tickets` están implementados y archivados.
