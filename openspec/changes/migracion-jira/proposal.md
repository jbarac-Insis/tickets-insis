# Proposal

## Why

Insis tiene años de historia en Jira: incidentes, pedidos, horas registradas y comentarios que los artefactos usan para análisis y planificación. Reemplazar Jira sin traer esa historia haría perder información y obligaría a consultar dos sistemas. La importación tiene que conservar las claves (`CT-2334` sigue siendo `CT-2334`) para que las referencias en correos, documentos y código sigan sirviendo.

## What Changes

- Importación desde Jira Cloud en línea (correo y token de API) o desde archivos JSON exportados.
- Conservación de claves, numeración, personas (`accountId`), flujos, tipos, prioridades, campos personalizados, comentarios, horas, vínculos, historial y, opcionalmente, adjuntos.
- Conversión de los textos de Jira (ADF) a Markdown.
- Ejecución repetible: volver a importar actualiza sin duplicar; importación incremental por fecha.
- Registro de cada ejecución, visible en Configuración → Importaciones.

## Capabilities

### New Capabilities
- `importacion-jira`: importación completa e incremental de datos de Jira.

### Modified Capabilities
- `interfaz-web`: se completa la pestaña Importaciones de Configuración.

## Impact

- Backend: comando de importación que se ejecuta con el mismo artefacto de la aplicación, en el servidor Linux o en Windows y registro de ejecuciones.
- Datos: carpeta de adjuntos con el volumen de los adjuntos descargados.
- Requiere `nucleo-tickets` y `actividad-tickets` archivados.

## Fuera de alcance

- Importar desde Jira Server o Data Center.
- Sincronización bidireccional o continua con Jira.
- Migrar tableros, sprints, filtros guardados o automatizaciones de Jira.
- Docker y docker-compose (el despliegue en Linux lo define el cambio `nucleo-tickets`).
