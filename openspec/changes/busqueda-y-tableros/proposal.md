# Proposal

## Why

Los artefactos de Insis (tableros de Consultoría Técnica, planificación de horas, seguimiento de incidentes) consultan Jira con JQL. Para que puedan apuntar a Tickets Insis sin reescribirse, la aplicación tiene que entender el mismo lenguaje de consulta y devolver los resultados con el mismo orden y paginación. Las personas, además, necesitan buscar, guardar sus búsquedas y ver el trabajo de cada proyecto en un tablero.

## What Changes

- Búsqueda con el subconjunto de JQL que usan los artefactos y las personas de Insis, con mensajes de error claros para lo que no se soporta.
- Paginación por posición (`startAt` / `maxResults`) y por token (`nextPageToken`).
- Filtros guardados, personales o compartidos.
- Exportación de resultados a CSV compatible con Excel en español.
- En la interfaz: inicio con indicadores, Mis tickets, Buscar (filtros básicos y JQL avanzado), filtros guardados en el menú y un tablero kanban por proyecto.

## Capabilities

### New Capabilities
- `busqueda-jql`: interpretación de JQL, ejecución de consultas, orden, paginación, filtros guardados y exportación.

### Modified Capabilities
- `interfaz-web`: se agregan las pantallas de búsqueda, Mis tickets, el tablero y los indicadores del inicio.

## Impact

- Backend: intérprete de JQL que traduce a consultas sobre PostgreSQL; índices para las búsquedas de texto.
- Requiere los cambios `nucleo-tickets` y `actividad-tickets` archivados (la búsqueda por texto incluye comentarios y la consulta `worklogDate`).

## Fuera de alcance

- Operadores históricos de JQL (`WAS`, `CHANGED`) y funciones de sprint o de versiones.
- Tableros scrum con sprints, backlog o diagramas de avance.
- Suscripciones por correo a filtros.
- Docker y docker-compose (el despliegue en Linux lo define el cambio `nucleo-tickets`).
