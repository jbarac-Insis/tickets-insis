# Spec Delta

## Purpose

Ofrecer una API REST con rutas y formatos de Jira, para scripts existentes y herramientas que hablan con Jira por HTTP.

## ADDED Requirements

### Requirement: Rutas compatibles
El sistema MUST ofrecer, en `/rest/api/2` y `/rest/api/3`: `GET myself`, `GET` y `POST search`, `GET` y `POST search/jql`, `GET`, `POST`, `PUT` y `DELETE issue`, `GET` y `POST issue/{key}/transitions`, `GET` y `POST issue/{key}/comment`, `GET` y `POST issue/{key}/worklog`, `GET project` y `GET project/{key}`, `GET field` y `POST issueLink`.

#### Scenario: Buscar con la API
- **GIVEN** un script con token
- **WHEN** llama `GET /rest/api/3/search/jql?jql=project=ACT&maxResults=10&fields=summary,status`
- **THEN** recibe `issues` con hasta 10 tickets de `ACT` y `nextPageToken` si hay más

#### Scenario: Ruta no soportada
- **GIVEN** un script con token
- **WHEN** llama `GET /rest/api/3/dashboard`
- **THEN** recibe 404 con `{"errorMessages": ["Operación no soportada por Tickets Insis."]}`

### Requirement: Formatos de texto por versión
En la versión 2, descripciones y comentarios MUST enviarse y recibirse como texto (Markdown). En la versión 3 MUST enviarse y recibirse en Atlassian Document Format (ADF), convirtiendo desde y hacia el Markdown guardado: párrafos, títulos, negrita, cursiva, código, listas, enlaces, tablas y menciones.

#### Scenario: Comentario en ADF
- **GIVEN** el ticket `ACT-100`
- **WHEN** se envía a `/rest/api/3/issue/ACT-100/comment` un cuerpo ADF con un párrafo en negrita
- **THEN** el comentario se guarda como `**texto**` y se devuelve en ADF al leerlo por la versión 3

#### Scenario: ADF inválido
- **GIVEN** el ticket `ACT-100`
- **WHEN** se envía un cuerpo ADF sin `type` ni `content`
- **THEN** el sistema responde 400 con `errorMessages`

### Requirement: Errores con forma de Jira
Los errores MUST devolverse como `{"errorMessages": [...], "errors": {campo: mensaje}}` con el código HTTP que usaría Jira (400, 401, 403, 404).

#### Scenario: Campo obligatorio
- **GIVEN** un script con token
- **WHEN** crea un ticket sin `summary`
- **THEN** recibe 400 con `errors.summary` igual a "El resumen es obligatorio."

#### Scenario: Sin permiso
- **GIVEN** el token de una persona con rol usuario
- **WHEN** llama `DELETE /rest/api/3/issue/ACT-100`
- **THEN** recibe 403 con `errorMessages`

### Requirement: Compatibilidad completa con mcp-atlassian por API
Que `mcp-atlassian` funcione apuntando su `JIRA_URL` a Tickets Insis (sin usar el conector MCP propio) MUST considerarse [PENDIENTE DEFINIR]: requiere relevar todas las llamadas que hace esa herramienta. Hasta definirlo, la vía soportada para Claude Code MUST ser el conector MCP propio.

#### Scenario: Vía soportada
- **GIVEN** un equipo que usa Claude Code
- **WHEN** consulta la documentación del conector
- **THEN** encuentra la instrucción de usar `/mcp` con un token personal, y la compatibilidad de `JIRA_URL` marcada como pendiente

#### Scenario: Llamada no relevada
- **GIVEN** `mcp-atlassian` apuntando por `JIRA_URL` a Tickets Insis
- **WHEN** llama una ruta no listada en esta especificación
- **THEN** recibe 404 con `errorMessages` y el registro del servidor anota la ruta pedida
