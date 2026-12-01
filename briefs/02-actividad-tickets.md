Quiero implementar la actividad de los tickets: comentarios, horas, adjuntos, vínculos, historial y avisos por correo de Tickets Insis.

Las especificaciones de este cambio ya están escritas en `openspec/changes/actividad-tickets/` (proposal.md y specs/). En los pasos `proposal` y `specs`, revisalas contra este brief, validalas con `npx openspec validate actividad-tickets --strict` y corregí solo lo necesario, sin reescribirlas. Las reglas del proyecto están en `CLAUDE.md`.

Funcionalidades:
1. Comentarios en Markdown (editar y borrar solo el autor o un administrador).
2. Registro de horas con recálculo del tiempo registrado y la estimación restante.
3. Adjuntos de hasta 50 MB: arrastrar, elegir o pegar con Ctrl+V, también desde el alta de pedido.
4. Vínculos entre tickets e historial de cambios.
5. Avisos por correo opcionales a seguidores, responsable e informante.

Reglas de negocio:
- El tiempo registrado es la suma de los registros; la estimación restante baja sin quedar negativa.
- Un ticket no se vincula consigo mismo y un vínculo no se repite.
- El aviso no se envía a quien hizo la acción; sin servidor de correo, la aplicación funciona igual.

Errores a manejar:
- Comentario vacío → rechazo con mensaje.
- Archivo de más de 50 MB → "El archivo supera los 50 MB."
- Falla del servidor de correo → la operación se completa y el error queda en el registro del servidor.

Fuera de alcance: visibilidad restringida de comentarios, vista previa de documentos de Office, avisos por Teams, Docker y docker-compose.

Stack: el Stack Convencional Chaná descrito en `CLAUDE.md` (Kotlin + Spring Boot 4.x en el puerto 8081, React + TypeScript + Vite en el 5173, PostgreSQL 16 local). Desarrollo en Windows sin Docker; despliegue en Linux con Java 21 y PostgreSQL 16 según la spec `despliegue`.

Estado actual: El cambio `nucleo-tickets` está implementado y archivado.
