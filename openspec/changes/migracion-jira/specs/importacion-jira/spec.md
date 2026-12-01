# Spec Delta

## Purpose

Traer a Tickets Insis los datos del Jira de Insis sin perder información ni claves, de forma repetible.

## ADDED Requirements

### Requirement: Importación en línea
El sistema MUST ofrecer un comando de importación que se conecte a Jira Cloud con la dirección del sitio, el correo y un token de API. El token MUST pedirse sin mostrarlo en pantalla si no se pasa por variable de entorno, y MUST NOT guardarse. El comando MUST aceptar la lista de proyectos (por defecto, todos), `--since <fecha>` y `--attachments`.

#### Scenario: Importar dos proyectos
- **GIVEN** el sitio `insis.atlassian.net` y un token válido
- **WHEN** se ejecuta la importación con los proyectos `CT` y `ACT`
- **THEN** se importan solo esos proyectos y el comando informa la cantidad de tickets, comentarios y horas importados

#### Scenario: Credenciales inválidas
- **GIVEN** un token vencido
- **WHEN** se ejecuta la importación
- **THEN** el comando termina con el mensaje "Jira rechazó las credenciales (401). Revise el correo y el token de API." sin modificar la base

### Requirement: Uso de la API de Jira
La importación en línea MUST usar `/rest/api/3/search/jql` con `nextPageToken`, `/rest/api/3/issue/{key}/comment`, `/rest/api/3/issue/{key}/worklog` y `/rest/api/3/issue/{key}/changelog` paginados, y `/rest/api/3/field`, `/rest/api/3/project`, `/rest/api/3/status`, `/rest/api/3/priority` e `/rest/api/3/issueLinkType`. Ante respuestas 429 o 5xx MUST reintentar con espera creciente, respetando `Retry-After`.

#### Scenario: Límite de Jira
- **GIVEN** Jira responde 429 con `Retry-After: 10`
- **WHEN** la importación recibe esa respuesta
- **THEN** espera 10 segundos y reintenta, sin perder datos

#### Scenario: Error persistente
- **GIVEN** Jira responde 500 en cinco reintentos seguidos para un ticket
- **WHEN** la importación lo procesa
- **THEN** registra el error con la clave, sigue con los demás tickets y la ejecución termina con estado "con errores"

### Requirement: Importación desde archivos
El comando MUST aceptar como alternativa archivos JSON o JSONL con tickets en el formato de la API de Jira (con `fields`, `renderedFields` opcional, `names` y `schema`), para importar sin conexión a Jira.

#### Scenario: Archivo JSONL
- **GIVEN** un archivo con un ticket de Jira por línea
- **WHEN** se ejecuta la importación indicando ese archivo
- **THEN** se importan los tickets con el mismo resultado que en línea, salvo los adjuntos

#### Scenario: Archivo mal formado
- **GIVEN** un archivo con una línea que no es JSON
- **WHEN** se ejecuta la importación
- **THEN** el comando indica el número de línea con error y sigue con las demás

### Requirement: Conservación de claves
Cada ticket importado MUST conservar su clave y número. Al terminar, el siguiente número de cada proyecto MUST ser el máximo importado más uno. Cada ticket MUST guardar el enlace a su original en Jira.

#### Scenario: Numeración después de importar
- **GIVEN** el proyecto `CT` importado con claves hasta `CT-2439`
- **WHEN** se crea un ticket nuevo en `CT`
- **THEN** recibe la clave `CT-2440`

#### Scenario: Clave ocupada por un ticket local
- **GIVEN** un ticket local `CT-5` creado antes de importar y un ticket `CT-5` en Jira
- **WHEN** se importa
- **THEN** la importación no lo pisa, registra el conflicto con ambas claves y la ejecución termina "con errores"

### Requirement: Personas importadas
Las personas MUST importarse con su `accountId` de Jira, nombre y correo (si Jira lo expone). Si ya existe una persona local con el mismo correo, MUST vincularse a ella. Las personas importadas MUST quedar activas, con rol usuario y sin contraseña: no pueden ingresar hasta que un administrador les asigne una.

#### Scenario: Vinculación por correo
- **GIVEN** la persona local Juan con correo `jbarac@insis.com.uy`
- **WHEN** se importa un ticket asignado al `accountId` de Juan en Jira con ese correo
- **THEN** el ticket queda asignado a la persona local Juan, que guarda ese `accountId`

#### Scenario: Persona sin correo visible
- **GIVEN** un usuario de Jira que no expone su correo
- **WHEN** se importa
- **THEN** se crea la persona con su `accountId` y nombre, sin correo

### Requirement: Configuración importada
La importación MUST crear o actualizar proyectos, tipos (con su nivel), prioridades, estados (con su categoría) y tipos de vínculo. El flujo de cada proyecto MUST armarse con los estados que usan sus tickets, ordenados por categoría (por hacer, en curso, terminado).

#### Scenario: Flujo armado
- **GIVEN** tickets de `CT` en Por Hacer, En Curso, Validación y Listo
- **WHEN** se importa
- **THEN** el flujo de `CT` empieza en Por Hacer, sigue con En Curso y Validación, y termina en Listo

#### Scenario: Estado sin categoría
- **GIVEN** un estado de Jira sin categoría informada
- **WHEN** se importa
- **THEN** se crea con categoría en curso y queda anotado en el registro de la ejecución

### Requirement: Campos personalizados importados
Los campos personalizados MUST importarse con su identificador (`customfield_<n>`), nombre y un tipo deducido del esquema de Jira (texto, número, fecha, lista, lista múltiple, persona). Los campos del sistema de Jira MUST NOT crearse como personalizados. El campo de fecha de inicio (`customfield_10015`) MUST cargarse en la fecha de inicio del ticket.

#### Scenario: Campo de lista
- **GIVEN** el campo "Área" de Jira, de tipo selección, con valor Desarrollo en `CT-10`
- **WHEN** se importa
- **THEN** existe el campo personalizado "Área" de tipo lista con la opción Desarrollo, y `CT-10` lo tiene cargado

#### Scenario: Tipo desconocido
- **GIVEN** un campo de una app de terceros con un esquema desconocido
- **WHEN** se importa
- **THEN** se crea como texto con el valor convertido a texto, y queda anotado en el registro

### Requirement: Contenido importado
Descripción, comentarios, horas (con su autor, fecha y detalle), seguidores, vínculos, padre y el historial de cambios MUST importarse. Los textos en ADF MUST convertirse a Markdown conservando títulos, listas, tablas, código, enlaces y menciones. Con `--attachments`, los adjuntos MUST descargarse; sin esa opción, MUST guardarse su nombre, tamaño y enlace original.

#### Scenario: Descripción con tabla
- **GIVEN** un ticket de Jira con una tabla y una lista en la descripción
- **WHEN** se importa
- **THEN** la descripción queda en Markdown con la tabla y la lista

#### Scenario: Adjunto que no se puede descargar
- **GIVEN** la opción `--attachments` y un adjunto borrado en Jira
- **WHEN** se importa
- **THEN** se guarda el adjunto con su enlace original, el error queda en el registro y la importación sigue

### Requirement: Importación repetible
Volver a importar MUST actualizar los tickets existentes sin duplicar comentarios, horas, vínculos ni historial (se identifican por su id de Jira). Con `--since`, MUST importar solo los tickets modificados en Jira desde esa fecha.

#### Scenario: Segunda ejecución
- **GIVEN** una importación completa ya hecha
- **WHEN** se ejecuta de nuevo sin cambios en Jira
- **THEN** la cantidad de tickets, comentarios y horas en Tickets Insis no cambia

#### Scenario: Incremental
- **GIVEN** una importación completa del 2026-11-30 y un comentario nuevo en `CT-2439` en Jira
- **WHEN** se importa con `--since 2026-11-30`
- **THEN** solo se procesa `CT-2439` y el comentario nuevo aparece una vez

### Requirement: Registro de ejecuciones
Cada ejecución MUST registrar inicio, fin, quién la ejecutó, origen (en línea o archivo), proyectos, cantidades importadas por tipo de dato, estado (en curso, terminada, con errores, fallida) y la lista de errores.

#### Scenario: Ejecución con errores
- **GIVEN** una importación en la que fallaron 2 tickets
- **WHEN** termina
- **THEN** queda registrada como "con errores", con las 2 claves y el motivo de cada una

#### Scenario: Ejecución interrumpida
- **GIVEN** una importación en curso
- **WHEN** se detiene el proceso
- **THEN** la ejecución queda como "fallida" y una nueva ejecución puede retomarla sin duplicar
