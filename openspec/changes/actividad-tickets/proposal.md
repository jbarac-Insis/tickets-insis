# Proposal

## Why

Un ticket no es solo su resumen: el trabajo queda registrado en sus comentarios, en las horas cargadas, en los adjuntos (capturas de pantalla, archivos de clientes) y en sus vínculos con otros tickets. Las horas registradas, además, alimentan los artefactos de planificación de Consultoría Técnica (horas por área, estimado contra real). Sin esto, la aplicación no reemplaza el uso diario de Jira.

## What Changes

- Comentarios en Markdown, editables y borrables por su autor o por un administrador.
- Registro de horas por persona y fecha, con recálculo del tiempo registrado y de la estimación restante.
- Adjuntos: subir varios archivos, descargarlos o verlos en el navegador, y borrarlos.
- Vínculos entre tickets con tipo y dirección (bloquea a, es bloqueado por, etc.).
- Consulta del historial completo de cambios del ticket.
- Avisos por correo a los seguidores, al responsable y al informante, si hay un servidor de correo configurado.
- En la interfaz: pestañas de comentarios, horas e historial; adjuntar arrastrando, con un botón o pegando una captura con Ctrl+V, también desde el alta de pedido; y vincular tickets.

## Capabilities

### New Capabilities
- `actividad`: comentarios, horas registradas, adjuntos, vínculos e historial de un ticket.
- `avisos-correo`: avisos por correo sobre la actividad de los tickets.

### Modified Capabilities
- `interfaz-web`: se agregan las pantallas y acciones de la actividad del ticket y los adjuntos en el alta de pedido.

## Impact

- Backend: nuevas operaciones sobre comentarios, horas, adjuntos, vínculos e historial; almacenamiento de archivos en una carpeta configurable del servidor.
- Configuración: parámetros opcionales del servidor de correo (SMTP).
- Requiere el cambio `nucleo-tickets` archivado.

## Fuera de alcance

- Visibilidad restringida de comentarios por grupo o rol.
- Vista previa en línea de documentos de Office.
- Avisos por Teams u otros canales distintos del correo.
- Docker y docker-compose (el despliegue en Linux lo define el cambio `nucleo-tickets`).
