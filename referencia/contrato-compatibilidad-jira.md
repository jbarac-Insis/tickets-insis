# Contrato de compatibilidad con Jira

Referencia para el cambio `conector-claude` (y para `busqueda-y-tableros` en lo que toca a JQL). Define qué herramientas MCP y rutas REST tiene que ofrecer Tickets Insis, con qué parámetros y con qué forma de respuesta, para que Claude, Claude Code y los artefactos de Insis trabajen igual que con Jira.

Las marcas **[PENDIENTE VERIFICAR]** indican datos que hay que confirmar contra la herramienta real antes de cerrar la implementación (capturando una respuesta de Jira o de `mcp-atlassian`). La implementación de referencia de la v1 (prototipo Node.js, carpeta `src/mcp.js` y `src/services/issues.js`) ya cumple la parte de Rovo y sirve para comparar respuestas.

---

## 1. Convenciones comunes

| Tema | Regla |
|---|---|
| Transporte MCP | Streamable HTTP en `POST /mcp`, sin estado (sin `Mcp-Session-Id`), respuestas JSON. |
| Autenticación | `Authorization: Bearer <token personal o token OAuth>`. Sin credenciales: 401 con `WWW-Authenticate: Bearer resource_metadata="<base>/.well-known/oauth-protected-resource"`. |
| Resultado de herramienta | `{ "content": [{ "type": "text", "text": "<JSON serializado>" }] }`. |
| Errores de herramienta | `{ "isError": true, "content": [{ "type": "text", "text": "<mensaje en español>" }] }`. Nunca trazas de pila ni SQL. |
| Fechas y horas | `yyyy-MM-dd'T'HH:mm:ss.SSSZ` con el desplazamiento de Montevideo, ej.: `2026-11-26T15:19:53.000-0300`. Fechas sin hora (`duedate`): `yyyy-MM-dd`. |
| Duraciones | Entrada: `2h 30m`, `1d` (8 h), `1w` (5 d), número solo = horas, coma o punto decimal. Salida: segundos (`timeSpentSeconds`) y texto (`timeSpent: "2h 30m"`). |
| Identificador de persona | `accountId`: el de Jira para personas importadas, `local:<uuid>` para las creadas en Tickets Insis. |
| Ids | Siempre como texto en JSON (`"id": "10234"`). |
| Texto enriquecido | Guardado en Markdown. Salida en Markdown salvo que se pida ADF. |

## 2. Forma JSON de un ticket (estilo API de Jira)

Usada por las herramientas de Rovo y por `/rest/api/2|3`.

```json
{
  "expand": "",
  "id": "10234",
  "self": "<base>/rest/api/3/issue/10234",
  "key": "CT-2334",
  "webUrl": "<base>/browse/CT-2334",
  "fields": {
    "summary": "Durazno – error al facturar",
    "description": "Texto en **Markdown** (o ADF si se pidió)",
    "status": {
      "self": "<base>/rest/api/3/status/3", "id": "3", "name": "En Curso", "description": "",
      "statusCategory": { "id": 4, "key": "indeterminate", "colorName": "yellow", "name": "En curso" }
    },
    "issuetype": { "id": "10001", "name": "Pedido", "subtask": false, "hierarchyLevel": 0, "description": "" },
    "priority": { "id": "3", "name": "Medium" },
    "labels": ["durazno", "facturacion"],
    "components": [{ "name": "GCI" }],
    "assignee": {
      "self": "<base>/rest/api/3/user?accountId=557058:abcd", "accountId": "557058:abcd",
      "displayName": "Juan Barac", "emailAddress": "jbarac@insis.com.uy", "active": true, "accountType": "atlassian"
    },
    "reporter": { "...": "igual que assignee" },
    "creator": { "...": "igual que assignee" },
    "created": "2026-11-26T15:19:53.000-0300",
    "updated": "2026-11-30T09:02:11.000-0300",
    "resolution": null,
    "resolutiondate": null,
    "statuscategorychangedate": "2026-11-27T10:00:00.000-0300",
    "project": { "self": "<base>/rest/api/3/project/10010", "id": "10010", "key": "CT", "name": "Consultoría Técnica", "projectTypeKey": "software" },
    "parent": { "id": "10200", "key": "CT-2300", "self": "...", "fields": { "summary": "...", "status": {}, "issuetype": {}, "priority": {} } },
    "subtasks": [],
    "duedate": "2026-12-05",
    "customfield_10015": "2026-11-27",
    "timeoriginalestimate": 28800,
    "aggregatetimeoriginalestimate": 28800,
    "timeestimate": 19800,
    "timespent": 9000,
    "aggregatetimespent": 9000,
    "timetracking": { "originalEstimate": "1d", "originalEstimateSeconds": 28800, "remainingEstimate": "5h 30m", "remainingEstimateSeconds": 19800, "timeSpent": "2h 30m", "timeSpentSeconds": 9000 },
    "worklog": { "startAt": 0, "maxResults": 1, "total": 1, "worklogs": [
      { "id": "501", "author": {}, "updateAuthor": {}, "comment": "análisis", "started": "2026-12-01T09:00:00.000-0300",
        "created": "...", "updated": "...", "timeSpent": "2h 30m", "timeSpentSeconds": 9000, "issueId": "10234" } ] },
    "comment": { "startAt": 0, "maxResults": 1, "total": 1, "comments": [
      { "id": "900", "author": {}, "body": "Ya lo estoy mirando", "created": "...", "updated": "..." } ] },
    "attachment": [ { "id": "77", "filename": "captura.png", "author": {}, "created": "...", "size": 48211, "mimeType": "image/png", "content": "<base>/api/attachments/77/content" } ],
    "issuelinks": [ { "id": "12", "type": { "id": "1", "name": "Blocks", "inward": "is blocked by", "outward": "blocks" }, "outwardIssue": { "key": "ACT-1", "fields": {} } } ],
    "watches": { "watchCount": 2, "isWatching": false },
    "customfield_10120": { "id": "10301", "value": "Desarrollo" }
  }
}
```

**Campos por defecto** (sin `fields`): `summary, description, status, issuetype, priority, labels, components, assignee, reporter, created, updated, resolution, project`.

**`*all` (o `*navigable`)**: todos los anteriores más `creator, resolutiondate, parent, subtasks, issuelinks, duedate, timeoriginalestimate, timeestimate, timespent, aggregatetimespent, aggregatetimeoriginalestimate, timetracking, worklog, comment, attachment, statuscategorychangedate, watches, customfield_10015` y todos los campos personalizados.

**Exclusión**: `-campo` quita un campo de la lista (ej.: `*all,-description`).

**Campos personalizados, por tipo**:

| Tipo | Valor JSON |
|---|---|
| texto | `"texto"` |
| número | `12.5` |
| fecha | `"2026-12-01"` |
| fecha y hora | `"2026-12-01T09:00:00.000-0300"` |
| lista | `{ "id": "10301", "value": "Desarrollo" }` |
| lista múltiple | `[{ "id": "...", "value": "..." }]` |
| persona | objeto persona como `assignee` |
| sin valor | `null` |

**Categorías de estado**: `new` (id 2, `blue-gray`, "Por hacer"), `indeterminate` (id 4, `yellow`, "En curso"), `done` (id 3, `green`, "Terminado").

## 3. Herramientas MCP con nombres de Atlassian Rovo

Usadas por los artefactos de Insis y por Claude con el conector Atlassian. En todas, `cloudId` es opcional y se ignora. `contentFormat` / `responseContentFormat` aceptan `markdown` (por defecto) o `adf`.

| Herramienta | Parámetros | Respuesta |
|---|---|---|
| `getAccessibleAtlassianResources` | — | `[{ "id": "tickets-insis", "url": "<base>", "name": "Tickets Insis", "scopes": ["read:jira-work","write:jira-work"] }]` |
| `atlassianUserInfo` | — | `{ "account_id", "name", "email", "account_type": "atlassian", "account_status": "active" }` |
| `searchJiraIssuesUsingJql` | `jql` (oblig.), `fields` (arreglo), `maxResults` (por defecto 50), `nextPageToken`, `responseContentFormat`, `searchResultMode` (`issues` \| `count` \| `all`), `actionSource` | `{ "issues": { "nodes": [ticket], "webUrl", "pageInfo": { "hasNextPage", "endCursor" } }, "nextPageToken"?, "total"? }`; con `count`: `{ "total" }` |
| `getJiraIssue` | `issueIdOrKey` (oblig.), `fields`, `expand`, `responseContentFormat`, `actionSource` | ticket |
| `createJiraIssue` | `projectKey`, `issueTypeName`, `summary` (oblig.), `description` (texto o ADF), `assignee_account_id`, `parent`, `additional_fields` (objeto con campos como en `fields` de Jira), `transition: { id }`, `contentFormat`, `responseContentFormat` | ticket creado |
| `editJiraIssue` | `issueIdOrKey`, `fields` (oblig.; `null` vacía un campo), `contentFormat`, `responseContentFormat` | ticket actualizado |
| `addCommentToJiraIssue` | `issueIdOrKey`, `commentBody` (oblig.), `commentId` (si se indica, edita), `contentFormat`, `commentVisibility` (se ignora) | `{ "id", "body", "author" }` |
| `getTransitionsForJiraIssue` | `issueIdOrKey` (oblig.), `expand` | `{ "transitions": [{ "id", "name", "to": status, "isAvailable": true }] }` — el id de la transición es el id del estado destino; se listan todos los estados del flujo salvo el actual |
| `transitionJiraIssue` | `issueIdOrKey`, `transition: { id }` (oblig.; id o nombre del estado), `fields`, `update`, `historyMetadata` | `{ "key", "ok": true }` |
| `addWorklogToJiraIssue` | `issueIdOrKey`, `timeSpent` (oblig.), `started`, `commentBody`, `worklogId` (si se indica, modifica), `visibility` (se ignora) | `{ "id", "timeSpentSeconds" }` |
| `createIssueLink` | `type` (nombre del tipo), `inwardIssue`, `outwardIssue` (oblig.), `comment` | `{ "id" }` |
| `getVisibleJiraProjects` | `searchString`, `action`, `expandIssueTypes`, `maxResults`, `startAt` | `{ "values": [proyecto + "issueTypes"], "total", "isLast" }` |
| `lookupJiraAccountId` | `searchString` (oblig.; nombre o correo), `showAvatar` | `[persona]` (máximo 20, solo activas) |

## 4. Herramientas MCP con nombres de `mcp-atlassian`

Usadas por los agentes y skills del ciclo Chaná desde Claude Code. Los nombres y parámetros son los de `mcp-atlassian` (`uvx mcp-atlassian`).

| Herramienta | Obligatorios | Opcionales |
|---|---|---|
| `jira_get_issue` | `issue_key` | `fields`, `expand`, `comment_limit` (por defecto 10), `properties`, `update_history` |
| `jira_search` | `jql` | `fields`, `limit` (1–50, por defecto 10), `start_at`, `projects_filter`, `expand`, `page_token`, `use_display_names` |
| `jira_create_issue` | `project_key`, `summary`, `issue_type` | `assignee` (correo, nombre o accountId), `description` (Markdown), `components` (separados por coma), `additional_fields` (objeto o JSON en texto) |
| `jira_update_issue` | `issue_key`, `fields` (objeto o JSON en texto) | `additional_fields`, `components`, `attachments` (rutas locales: no aplica en servidor remoto; devolver aviso) |
| `jira_delete_issue` | `issue_key` | — (solo administradores) |
| `jira_batch_create_issues` | `issues` (arreglo o JSON en texto con `project_key`, `summary`, `issue_type`, `description`, `assignee`, `components`) | `validate_only` |
| `jira_get_transitions` | `issue_key` | — |
| `jira_transition_issue` | `issue_key`, `transition_id` | `fields`, `comment` |
| `jira_get_all_projects` | — | `include_archived` |
| `jira_get_project_issues` | `project_key` | `limit`, `start_at` |
| `jira_add_comment` | `issue_key`, `body` (alias `comment`) | `visibility`, `public` (se ignoran) |
| `jira_add_worklog` | `issue_key`, `time_spent` | `comment`, `started`, `original_estimate`, `remaining_estimate` |
| `jira_get_worklog` | `issue_key` | — |
| `jira_get_user_profile` | `user_identifier` (correo, nombre o accountId) | — |
| `jira_search_fields` | — | `keyword`, `limit` (por defecto 10), `refresh` |
| `jira_get_link_types` | — | `name_filter` |
| `jira_create_issue_link` | `link_type`, `inward_issue_key`, `outward_issue_key` | `comment`, `comment_visibility` |
| `jira_remove_issue_link` | `link_id` | — |
| `jira_link_to_epic` | `issue_key`, `epic_key` | — (asigna la épica como padre) |

**Forma de respuesta simplificada** (la que devuelve `mcp-atlassian`). **[PENDIENTE VERIFICAR]** contra la versión instalada, capturando una respuesta real de `jira_get_issue` y `jira_search` sobre un ticket de Jira antes de cerrar la implementación:

```json
{
  "id": "10234",
  "key": "CT-2334",
  "summary": "Durazno – error al facturar",
  "url": "<base>/browse/CT-2334",
  "description": "Texto en Markdown",
  "status": { "name": "En Curso", "category": "En curso", "color": "yellow" },
  "issue_type": { "name": "Pedido" },
  "priority": { "name": "Medium" },
  "assignee": { "display_name": "Juan Barac", "name": "Juan Barac", "email": "jbarac@insis.com.uy", "account_id": "557058:abcd" },
  "reporter": { "...": "igual que assignee" },
  "labels": ["durazno"],
  "components": ["GCI"],
  "created": "2026-11-26T15:19:53.000-0300",
  "updated": "2026-11-30T09:02:11.000-0300",
  "comments": [ { "id": "900", "author": "Juan Barac", "body": "Ya lo estoy mirando", "created": "..." } ],
  "customfield_10120": { "value": "Desarrollo" }
}
```

`jira_search` y `jira_get_project_issues`: `{ "total", "start_at", "max_results", "issues": [ticket simplificado], "next_page_token"? }`.

## 5. API REST compatible

Prefijos `/rest/api/2` (texto en Markdown) y `/rest/api/3` (texto en ADF). Autenticación Bearer o Basic (`correo:token`).

| Método y ruta | Notas |
|---|---|
| `GET /myself` | persona autenticada |
| `GET\|POST /search` | `jql`, `startAt`, `maxResults` (máx. 1000), `fields`, `expand`; respuesta `{ startAt, maxResults, total, issues }` |
| `GET\|POST /search/jql` | `jql`, `maxResults`, `nextPageToken`, `fields`; respuesta `{ issues, nextPageToken?, isLast }` |
| `GET /issue/{key}` | `fields`, `expand` |
| `POST /issue` | `{ fields: { project: { key }, issuetype: { name }, summary, ... } }` → `{ id, key, self }` (201) |
| `PUT /issue/{key}` | `{ fields }` → 204 |
| `DELETE /issue/{key}` | solo administradores → 204 |
| `GET\|POST /issue/{key}/transitions` | `POST { transition: { id }, fields? }` → 204 |
| `GET\|POST /issue/{key}/comment` | `POST { body }` → comentario (201) |
| `GET\|POST /issue/{key}/worklog` | `POST { timeSpent \| timeSpentSeconds, started?, comment? }` → registro (201) |
| `GET /project`, `GET /project/{key}` | proyectos con `issueTypes` |
| `GET /field` | `[{ id, key, name, custom, schema: { type, custom? } }]` |
| `POST /issueLink` | `{ type: { name }, inwardIssue: { key }, outwardIssue: { key } }` → 201 |

**Errores**: `{ "errorMessages": ["..."], "errors": { "campo": "mensaje" } }` con 400, 401, 403 o 404.

## 6. Subconjunto de JQL

Ver el spec `busqueda-jql` del cambio `busqueda-y-tableros`. Resumen de lo que usan los artefactos de Insis y por eso es prioritario:

- `project in (...)`, `status`, `statusCategory`, `assignee = currentUser()`, `resolution is EMPTY`.
- Fechas relativas (`updated >= -7d`) y `startOfMonth(-1)` / `startOfWeek()`.
- `worklogDate` y `worklogAuthor` (planificación de horas).
- `text ~ "..."` y `summary ~ "..."`.
- Campos personalizados por nombre (`"Área" = Desarrollo`) y por `cf[n]`.
- `ORDER BY updated DESC`, `ORDER BY priority DESC, created ASC`.
