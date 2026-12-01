Quiero implementar el conector para Claude y la API compatible con Jira de Tickets Insis.

Las especificaciones de este cambio ya están escritas en `openspec/changes/conector-claude/` (proposal.md y specs/). En los pasos `proposal` y `specs`, revisalas contra este brief, validalas con `npx openspec validate conector-claude --strict` y corregí solo lo necesario, sin reescribirlas. Las reglas del proyecto están en `CLAUDE.md`.

Funcionalidades:
1. Tokens personales y OAuth 2.1 con registro dinámico y PKCE.
2. Servidor MCP en `/mcp` con las herramientas de Atlassian Rovo (artefactos) y de `mcp-atlassian` (ciclo Chaná), según `referencia/contrato-compatibilidad-jira.md`.
3. API REST compatible en `/rest/api/2` y `/rest/api/3`.
4. En Mi perfil: tokens e instrucciones de conexión.

Reglas de negocio:
- Toda acción hecha por el conector queda a nombre de la persona dueña del token, con sus permisos.
- Los nombres de herramientas, parámetros y formas de respuesta son los del contrato; lo marcado [PENDIENTE VERIFICAR] se confirma con una respuesta real antes de cerrar.
- `cloudId` se acepta y se ignora.

Errores a manejar:
- Sin credenciales → 401 con `WWW-Authenticate` apuntando a los metadatos OAuth.
- Parámetro obligatorio faltante o ticket inexistente → `isError` con mensaje en español.
- Errores de la API compatible → `{errorMessages, errors}` con el código que usaría Jira.

Fuera de alcance: herramientas de Confluence, sprints y versiones; webhooks; `/rest/agile`; Docker y docker-compose.

Stack: el Stack Convencional Chaná descrito en `CLAUDE.md` (Kotlin + Spring Boot 4.x en el puerto 8081, React + TypeScript + Vite en el 5173, PostgreSQL 16 local). Desarrollo en Windows sin Docker; despliegue en Linux con Java 21 y PostgreSQL 16 según la spec `despliegue`.

Estado actual: Los cambios 1 a 3 están implementados y archivados. Para la demostración, este cambio permite que el propio ciclo Chaná tome sus historias de usuario de Tickets Insis.
