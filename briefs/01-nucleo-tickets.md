Quiero implementar el núcleo de Tickets Insis: ingreso, administración, tickets y la interfaz web básica.

Las especificaciones de este cambio ya están escritas en `openspec/changes/nucleo-tickets/` (proposal.md y specs/). En los pasos `proposal` y `specs`, revisalas contra este brief, validalas con `npx openspec validate nucleo-tickets --strict` y corregí solo lo necesario, sin reescribirlas. Las reglas del proyecto están en `CLAUDE.md`.

Funcionalidades:
1. Ingreso con usuario o correo y contraseña, sesión de 14 días, roles administrador y usuario, comando para crear el primer administrador.
2. Administración de personas, proyectos (con su flujo de estados y sus tipos), catálogos y campos personalizados.
3. Alta, edición con historial, cambio de estado, jerarquía (padre y subtareas), seguidores y borrado de tickets.
4. Interfaz web: ingreso, estructura general, inicio, alta de pedido, detalle del ticket, configuración y perfil.
5. Despliegue: JAR único con la interfaz incluida, configuración externa, migraciones de esquema, servicio systemd, verificación de estado y guía de instalación para Linux.

Reglas de negocio:
- La clave de un ticket es `<PROYECTO>-<número>` correlativo, segura ante altas simultáneas, y no cambia nunca.
- Cada cambio de campo queda en el historial (salvo que el valor no cambie).
- Duraciones: 1d = 8h, 1w = 5d, número solo = horas.
- Fechas en UTC, mostradas en America/Montevideo.
- La aplicación tiene que poder instalarse en un servidor Linux con PostgreSQL desde este primer cambio.

Errores a manejar:
- Credenciales incorrectas → mensaje genérico; 10 intentos fallidos en 15 minutos → bloqueo temporal.
- Acción de administrador hecha por un usuario → 403 "Solo administradores."
- Resumen vacío o de más de 255 caracteres → error de validación con mensaje claro.
- Falta configuración o falla una migración al arrancar → la aplicación no arranca y dice qué falta.

Fuera de alcance: comentarios, horas, adjuntos, vínculos y avisos (cambio 2); búsqueda JQL y tableros (cambio 3); conector para Claude (cambio 4); importación de Jira (cambio 5); SSO; permisos por proyecto; Docker y docker-compose.

Stack: el Stack Convencional Chaná descrito en `CLAUDE.md` (Kotlin + Spring Boot 4.x en el puerto 8081, React + TypeScript + Vite en el 5173, PostgreSQL 16 local). Desarrollo en Windows sin Docker; despliegue en Linux con Java 21 y PostgreSQL 16 según la spec `despliegue`.

Estado actual: Es el primer cambio: el repositorio está vacío salvo `openspec/`, `referencia/`, `briefs/` y `CLAUDE.md`. Hay que crear `backend/` y `frontend/` según el Stack Convencional.
