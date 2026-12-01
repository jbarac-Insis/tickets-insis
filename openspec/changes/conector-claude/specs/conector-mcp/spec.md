# Spec Delta

## Purpose

Ofrecer un servidor MCP que Claude y Claude Code usen como si fuera Jira: mismos nombres de herramientas, mismos parámetros y misma forma de respuesta, según `referencia/contrato-compatibilidad-jira.md`.

## ADDED Requirements

### Requirement: Servidor MCP
El sistema MUST ofrecer un servidor MCP en `/mcp` con transporte Streamable HTTP, sin estado de sesión, que responda `initialize`, `tools/list` y `tools/call`. Sin credenciales válidas MUST responder 401 con el encabezado `WWW-Authenticate` que apunta a `/.well-known/oauth-protected-resource`.

#### Scenario: Conectar desde Claude Code
- **GIVEN** el token de Juan
- **WHEN** se ejecuta `claude mcp add --transport http tickets-insis http://10.10.10.92:8081/mcp --header "Authorization: Bearer <token>"` y se listan las herramientas
- **THEN** Claude Code muestra las herramientas del conector

#### Scenario: Sin credenciales
- **GIVEN** un cliente sin token
- **WHEN** llama a `/mcp`
- **THEN** recibe 401 con `WWW-Authenticate: Bearer resource_metadata="<base>/.well-known/oauth-protected-resource"`

### Requirement: Herramientas con nombres de Atlassian Rovo
El servidor MUST ofrecer `getAccessibleAtlassianResources`, `atlassianUserInfo`, `searchJiraIssuesUsingJql`, `getJiraIssue`, `createJiraIssue`, `editJiraIssue`, `addCommentToJiraIssue`, `getTransitionsForJiraIssue`, `transitionJiraIssue`, `addWorklogToJiraIssue`, `createIssueLink`, `getVisibleJiraProjects` y `lookupJiraAccountId`, con los parámetros del contrato. El parámetro `cloudId` MUST aceptarse y no tener efecto.

#### Scenario: Artefacto que busca con JQL
- **GIVEN** un artefacto de Insis que llama `searchJiraIssuesUsingJql` con `cloudId`, `jql` y `fields`
- **WHEN** el conector apunta a Tickets Insis
- **THEN** recibe `issues.nodes` con `key` y los `fields` pedidos, y `pageInfo` con `hasNextPage` y `endCursor`

#### Scenario: Clave inexistente
- **GIVEN** el conector
- **WHEN** se llama `getJiraIssue` con `issueIdOrKey` igual a `ACT-99999`
- **THEN** la respuesta tiene `isError` en verdadero y el texto "No existe el ticket ACT-99999."

### Requirement: Herramientas con nombres de mcp-atlassian
El servidor MUST ofrecer `jira_get_issue`, `jira_search`, `jira_create_issue`, `jira_update_issue`, `jira_delete_issue`, `jira_batch_create_issues`, `jira_get_transitions`, `jira_transition_issue`, `jira_get_all_projects`, `jira_get_project_issues`, `jira_add_comment`, `jira_add_worklog`, `jira_get_worklog`, `jira_get_user_profile`, `jira_search_fields`, `jira_get_link_types`, `jira_create_issue_link`, `jira_remove_issue_link` y `jira_link_to_epic`, con los parámetros del contrato.

#### Scenario: El ciclo Chaná lee una historia de usuario
- **GIVEN** el agente `sdd-functional-analyst` configurado con el servidor `tickets-insis`
- **WHEN** llama `jira_get_issue` con `issue_key` igual a `CHANA-12`
- **THEN** recibe resumen, descripción en Markdown, estado, responsable, comentarios y campos personalizados de `CHANA-12`

#### Scenario: Crear historias en lote
- **GIVEN** el proyecto `CHANA`
- **WHEN** se llama `jira_batch_create_issues` con tres historias
- **THEN** se crean `CHANA-13`, `CHANA-14` y `CHANA-15` y la respuesta lista las tres claves

#### Scenario: Parámetro obligatorio faltante
- **GIVEN** el conector
- **WHEN** se llama `jira_create_issue` sin `summary`
- **THEN** la respuesta tiene `isError` en verdadero y el texto indica que `summary` es obligatorio

### Requirement: Selección de campos
Las herramientas de lectura MUST aceptar `fields` como lista separada por comas o arreglo. Sin `fields` MUST devolver los campos por defecto del contrato; `*all` MUST devolver todos; un campo precedido de `-` MUST excluirse. Los campos personalizados MUST poder pedirse por `customfield_<n>`.

#### Scenario: Todos menos la descripción
- **GIVEN** el ticket `ACT-100`
- **WHEN** se llama `jira_get_issue` con `fields` igual a `*all,-description`
- **THEN** la respuesta incluye todos los campos salvo `description`

#### Scenario: Campo desconocido
- **GIVEN** el ticket `ACT-100`
- **WHEN** se pide `fields` igual a `summary,customfield_99999`
- **THEN** la respuesta trae `summary` y omite el campo desconocido, sin error

### Requirement: Formato de respuesta compatible
Las herramientas de Rovo MUST responder con la forma JSON de la API de Jira (`key`, `id`, `self` y `fields` con objetos anidados) y las de `mcp-atlassian` con la forma simplificada de esa herramienta, ambas según el contrato. Las fechas MUST tener el formato `2026-11-26T15:19:53.000-0300`. Los textos MUST ir en Markdown, salvo que una herramienta de Rovo pida ADF con `responseContentFormat`.

#### Scenario: Forma de un ticket
- **GIVEN** el ticket `ACT-100` asignado a Juan
- **WHEN** se llama `getJiraIssue` y luego `jira_get_issue`
- **THEN** la primera respuesta tiene `fields.assignee.accountId`, `fields.status.statusCategory.key` y `fields.created` como Jira, y la segunda la forma simplificada de `mcp-atlassian` descrita en el contrato

#### Scenario: Error interno
- **GIVEN** la base de datos no disponible
- **WHEN** se llama cualquier herramienta
- **THEN** la respuesta tiene `isError` en verdadero con un mensaje legible, sin detalles internos

### Requirement: Acciones a nombre de la persona
Toda acción de escritura hecha por el conector MUST quedar registrada a nombre de la persona dueña del token, con los mismos permisos que tiene en la interfaz. `jira_delete_issue` MUST exigir rol administrador.

#### Scenario: Comentario desde Claude Code
- **GIVEN** el token de Juan
- **WHEN** Claude Code llama `jira_add_comment` sobre `CHANA-12`
- **THEN** el comentario aparece con autor Juan y se avisa a los seguidores

#### Scenario: Borrado sin permiso
- **GIVEN** el token de una persona con rol usuario
- **WHEN** se llama `jira_delete_issue`
- **THEN** la respuesta tiene `isError` en verdadero y el texto "Solo administradores."
