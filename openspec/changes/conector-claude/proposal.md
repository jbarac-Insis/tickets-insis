# Proposal

## Why

Hoy Claude trabaja con Jira por dos caminos: los artefactos de Insis usan el conector Atlassian de Claude (herramientas de Atlassian Rovo, como `searchJiraIssuesUsingJql`) y el ciclo de desarrollo Chaná usa `mcp-atlassian` desde Claude Code (herramientas como `jira_get_issue` y `jira_create_issue`) para leer historias de usuario y generar tickets. Para reemplazar Jira sin cambiar esa forma de trabajar, Tickets Insis tiene que ofrecer un conector MCP propio que responda a los mismos nombres de herramientas, con los mismos parámetros y la misma forma de respuesta, y una API REST compatible para scripts.

## What Changes

- Tokens personales de acceso para Claude Code, scripts e integraciones.
- Autorización OAuth 2.1 con registro dinámico, para agregar la aplicación como conector personalizado en Claude.
- Servidor MCP en `/mcp` con las herramientas de Atlassian Rovo y de `mcp-atlassian` usadas por Insis, según `referencia/contrato-compatibilidad-jira.md`.
- API REST compatible con Jira en `/rest/api/2` y `/rest/api/3` para las operaciones básicas.
- En la interfaz: gestión de tokens en Mi perfil y la dirección del conector con instrucciones.

## Capabilities

### New Capabilities
- `acceso-programatico`: tokens personales y OAuth 2.1.
- `conector-mcp`: servidor MCP compatible con las herramientas de Jira que usan Claude y Claude Code.
- `api-compatible-jira`: API REST con rutas y formatos de Jira.

### Modified Capabilities
- `interfaz-web`: se agregan los tokens y las instrucciones de conexión en Mi perfil.

## Impact

- Backend: endpoints `/mcp`, `/oauth/*`, `/.well-known/*` y `/rest/api/*`; conversión entre Markdown y Atlassian Document Format (ADF).
- Desarrollo: el ciclo Chaná puede usar Tickets Insis como fuente de historias de usuario cambiando solo la configuración del servidor MCP.
- Requiere `nucleo-tickets`, `actividad-tickets` y `busqueda-y-tableros` archivados.

## Fuera de alcance

- Herramientas de Confluence, de sprints, de tableros ágiles y de versiones de `mcp-atlassian`.
- Webhooks.
- API de Jira Software (`/rest/agile/*`).
- Docker y docker-compose (el despliegue en Linux lo define el cambio `nucleo-tickets`).
