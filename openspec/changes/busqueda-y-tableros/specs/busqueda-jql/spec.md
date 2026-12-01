# Spec Delta

## Purpose

Permitir que personas y artefactos busquen tickets con JQL, con el mismo comportamiento que Jira en el subconjunto que usa Insis.

## ADDED Requirements

### Requirement: Gramática soportada
El sistema MUST interpretar consultas JQL con condiciones `campo operador valor`, combinadas con `AND`, `OR`, `NOT` y paréntesis, y una cláusula `ORDER BY` opcional con `ASC` o `DESC` por campo. Los operadores soportados MUST ser `=`, `!=`, `>`, `>=`, `<`, `<=`, `~`, `!~`, `IN`, `NOT IN`, `IS EMPTY`, `IS NOT EMPTY` (y `NULL` como sinónimo de `EMPTY`). Palabras clave, operadores y nombres de campo MUST ser indiferentes a mayúsculas.

#### Scenario: Combinación con paréntesis
- **GIVEN** tickets de los proyectos `ACT` y `CT` en distintos estados
- **WHEN** se busca `project in (ACT, CT) AND (status = "En Curso" OR assignee is EMPTY) ORDER BY priority DESC, updated`
- **THEN** se obtienen los tickets de esos proyectos que están En Curso o sin responsable, de mayor a menor prioridad y, a igual prioridad, del menos al más recientemente modificado

#### Scenario: Error de sintaxis
- **GIVEN** cualquier base de tickets
- **WHEN** se busca `project = ACT AND (status = Listo`
- **THEN** el sistema responde 400 con un mensaje que indica que falta cerrar un paréntesis y la posición del error

### Requirement: Campos consultables
El sistema MUST soportar los campos `project`, `key` (alias `issuekey`, `id`), `summary`, `description`, `comment`, `text`, `status`, `statusCategory`, `priority`, `issuetype` (alias `type`), `assignee`, `reporter`, `creator`, `labels`, `component`, `parent`, `created`, `updated`, `resolutiondate` (alias `resolved`), `duedate` (alias `due`), `resolution`, `worklogAuthor`, `worklogDate`, `timespent`, `originalEstimate`, `remainingEstimate` y `watcher`.

#### Scenario: Búsqueda por categoría de estado
- **GIVEN** tickets en Listo, Desestimada y En Curso
- **WHEN** se busca `statusCategory != Done`
- **THEN** se obtienen solo los tickets En Curso

#### Scenario: Campo inexistente
- **GIVEN** cualquier base de tickets
- **WHEN** se busca `sprint = 5`
- **THEN** el sistema responde 400 con el mensaje "El campo 'sprint' no existe o no se puede consultar."

### Requirement: Valores de personas
En los campos de persona, el sistema MUST aceptar `accountId`, correo, nombre de usuario o nombre visible, y la función `currentUser()`, que corresponde a quien consulta. Un valor que no corresponde a ninguna persona MUST NOT dar error: la condición no encuentra tickets.

#### Scenario: Mis tickets abiertos
- **GIVEN** la persona Juan con tickets asignados abiertos y cerrados
- **WHEN** Juan busca `assignee = currentUser() AND resolution is EMPTY`
- **THEN** obtiene solo sus tickets abiertos

#### Scenario: Persona inexistente
- **GIVEN** cualquier base de tickets
- **WHEN** se busca `assignee = "nadie@insis.com.uy"`
- **THEN** el resultado está vacío y no hay error

### Requirement: Fechas
Los campos de fecha MUST aceptar fechas `yyyy-MM-dd` o `yyyy-MM-dd HH:mm` (hora de Montevideo), fechas relativas (`-7d`, `-2w`, `-4h`, `-30m`, `1d`) y las funciones `now()`, `startOfDay()`, `endOfDay()`, `startOfWeek()`, `endOfWeek()`, `startOfMonth()`, `endOfMonth()`, `startOfYear()` y `endOfYear()`, con desplazamiento opcional (`startOfMonth(-1)`). La semana MUST empezar el lunes.

#### Scenario: Modificados en los últimos 7 días
- **GIVEN** tickets modificados hace 3 y hace 10 días
- **WHEN** se busca `updated >= -7d`
- **THEN** se obtiene solo el modificado hace 3 días

#### Scenario: Mes anterior
- **GIVEN** la fecha actual 2026-12-01
- **WHEN** se busca `created >= startOfMonth(-1) AND created < startOfMonth()`
- **THEN** se obtienen los tickets creados en noviembre de 2026

#### Scenario: Fecha inválida
- **GIVEN** cualquier base de tickets
- **WHEN** se busca `created > "31/12/2026"`
- **THEN** el sistema responde 400 con un mensaje que indica el formato de fecha esperado

### Requirement: Texto
El operador `~` MUST buscar por palabras, sin distinguir mayúsculas ni acentos, y aceptar el comodín `*` al final de una palabra. El campo `text` MUST buscar en resumen, descripción, comentarios y clave. Los operadores `=` y `!=` sobre `summary` MUST NOT aceptarse, como en Jira.

#### Scenario: Búsqueda por texto
- **GIVEN** un ticket con resumen "Error al facturar en Durazno" y otro con un comentario que dice "facturación"
- **WHEN** se busca `text ~ "factur*"`
- **THEN** se obtienen ambos tickets

#### Scenario: Igualdad sobre el resumen
- **GIVEN** cualquier base de tickets
- **WHEN** se busca `summary = "Error"`
- **THEN** el sistema responde 400 indicando que para el resumen se usa `~`

### Requirement: Campos personalizados y prioridad
Los campos personalizados MUST poder consultarse por nombre entre comillas, por `cf[<n>]` o por `customfield_<n>`, con los operadores que correspondan a su tipo. La prioridad MUST admitir comparaciones (`priority >= High`) según su orden configurado.

#### Scenario: Campo personalizado por nombre
- **GIVEN** el campo personalizado "Área" (`customfield_10120`) y tickets con Área Desarrollo y Soporte
- **WHEN** se busca `"Área" = Desarrollo` y luego `cf[10120] = Desarrollo`
- **THEN** ambas consultas devuelven los mismos tickets, solo los de Desarrollo

#### Scenario: Prioridad alta o mayor
- **GIVEN** tickets con prioridad Highest, High y Medium
- **WHEN** se busca `priority >= High`
- **THEN** se obtienen los de Highest y High

#### Scenario: Opción inexistente
- **GIVEN** el campo "Área" sin la opción "Ventas"
- **WHEN** se busca `"Área" = Ventas`
- **THEN** el resultado está vacío y no hay error

### Requirement: Operadores no soportados
El sistema MUST responder 400 con un mensaje claro cuando la consulta usa `WAS`, `CHANGED`, funciones de sprint o de versiones, o cualquier función no listada en esta especificación.

#### Scenario: Operador histórico
- **GIVEN** cualquier base de tickets
- **WHEN** se busca `status WAS "En Curso"`
- **THEN** el sistema responde 400 con el mensaje "El operador WAS no está soportado."

#### Scenario: Función desconocida
- **GIVEN** cualquier base de tickets
- **WHEN** se busca `sprint in openSprints()`
- **THEN** el sistema responde 400 indicando que el campo o la función no están soportados

### Requirement: Orden y paginación
Sin `ORDER BY`, los resultados MUST ordenarse por `created DESC`. El sistema MUST paginar con `startAt` y `maxResults` (por defecto 50, máximo 1000) e informar el total, y además con `nextPageToken`: cada página MUST devolver el token de la siguiente mientras haya más resultados. Ordenar por un campo que no se puede ordenar MUST dar error 400.

#### Scenario: Recorrer por token
- **GIVEN** 120 tickets que cumplen la consulta
- **WHEN** se piden páginas de 50 usando el `nextPageToken` de cada respuesta
- **THEN** se obtienen 50, 50 y 20 tickets, sin repetidos, y la última página no trae token

#### Scenario: Página por posición
- **GIVEN** 120 tickets que cumplen la consulta
- **WHEN** se pide `startAt=100` y `maxResults=50`
- **THEN** se obtienen 20 tickets y el total informado es 120

#### Scenario: Orden inválido
- **GIVEN** cualquier base de tickets
- **WHEN** se busca `project = ACT ORDER BY comment`
- **THEN** el sistema responde 400 indicando que no se puede ordenar por ese campo

### Requirement: Filtros guardados
Cada persona MUST poder guardar una consulta con nombre, marcarla como compartida para que la vean todas las personas, modificarla y borrarla. Solo el dueño o un administrador MUST poder modificar o borrar un filtro. Los filtros MUST poder usarse en las consultas con `filter = <id>` o `filter = "<nombre>"`.

#### Scenario: Guardar y compartir
- **GIVEN** Juan con la consulta `project = CT AND statusCategory != Done`
- **WHEN** la guarda como "CT abiertos" compartida
- **THEN** Horacio ve "CT abiertos" en su lista de filtros y puede ejecutarlo

#### Scenario: Usar un filtro dentro de otra consulta
- **GIVEN** el filtro "CT abiertos"
- **WHEN** se busca `filter = "CT abiertos" AND assignee = currentUser()`
- **THEN** se obtienen los tickets abiertos de CT asignados a quien consulta

#### Scenario: Borrar un filtro ajeno
- **GIVEN** el filtro compartido "CT abiertos" de Juan
- **WHEN** Horacio, con rol usuario, intenta borrarlo
- **THEN** el sistema responde 403

### Requirement: Exportación a CSV
El sistema MUST exportar el resultado de una consulta a CSV con separador `;`, codificación UTF-8 con marca BOM (para que Excel en español lo abra bien) y las columnas clave, resumen, estado, tipo, prioridad, responsable, informante, creado, modificado, vencimiento y tiempo registrado en horas. La exportación MUST incluir todos los resultados, sin el límite de página.

#### Scenario: Exportar
- **GIVEN** 1500 tickets que cumplen la consulta `project = CT`
- **WHEN** se exporta a CSV
- **THEN** el archivo tiene el encabezado y 1500 filas, separadas por `;`, y los acentos se ven bien al abrirlo en Excel

#### Scenario: Consulta inválida
- **GIVEN** la consulta `project = CT AND (`
- **WHEN** se pide exportar
- **THEN** el sistema responde 400 con el error de sintaxis y no genera archivo
