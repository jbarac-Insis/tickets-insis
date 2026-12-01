# Proposal

## Why

Insis paga Jira, pero hoy lo usa casi solo para registrar y recibir pedidos e incidentes: la planificación y el seguimiento ya se hacen en artefactos de Claude que leen sus datos. Tickets Insis reemplaza ese uso con una aplicación propia, construida con el stack del Programa Chaná, para que Insis controle sus datos y pueda desarrollar con Claude Code tomando los tickets como fuente, igual que hoy con Jira.

Este es el primer cambio de una serie de cinco. Construye el núcleo: personas, proyectos, configuración y tickets, con su interfaz web. Los demás cambios agregan la actividad de cada ticket, la búsqueda, la integración con Claude y la importación desde Jira.

## What Changes

- Inicio de sesión con usuarios propios de la aplicación, roles de administrador y usuario, y cierre de sesión.
- Administración de personas, proyectos (con su flujo de estados y sus tipos de ticket), catálogos (estados, tipos, prioridades, tipos de vínculo) y campos personalizados.
- Alta, consulta, edición y cambio de estado de tickets, con clave correlativa por proyecto (por ejemplo `ACT-100`), subtareas, etiquetas, componentes, fechas, estimación, seguidores e historial de cambios.
- Interfaz web en español con la identidad de Insis: ingreso, estructura general, alta de pedido, detalle del ticket, administración y perfil.
- Despliegue: un único artefacto ejecutable con la interfaz incluida, configuración externa, esquema versionado, servicio systemd y guía de instalación para Linux (y Windows) con PostgreSQL.
- Datos iniciales: los estados, tipos, prioridades y tipos de vínculo que usa Insis en Jira.

## Capabilities

### New Capabilities
- `autenticacion`: ingreso, sesión, contraseñas, roles y protección de las solicitudes que modifican datos.
- `administracion`: personas, proyectos, flujos de estados, catálogos y campos personalizados.
- `tickets`: ciclo de vida de un ticket: alta, edición con historial, transiciones, jerarquía, estimaciones, seguidores y borrado.
- `interfaz-web`: las pantallas de la aplicación y su comportamiento visible para la persona usuaria.
- `despliegue`: empaquetado, configuración, migraciones de esquema, servicio en Linux, registros, verificación de estado e instalación.

### Modified Capabilities
<!-- Ninguna: es el primer cambio del proyecto. -->

## Impact

- Proyecto nuevo: backend Kotlin + Spring Boot en el puerto 8081 y frontend React + TypeScript (Vite) en el puerto 5173, según CLAUDE.md.
- Base PostgreSQL 16 nueva, configurada por propiedades externas y con el esquema gestionado por migraciones versionadas.
- Operación: la aplicación se instala en un servidor Linux como servicio; en desarrollo se usa en Windows sin Docker.
- Sienta el modelo de datos que usan los cambios siguientes (`actividad-tickets`, `busqueda-y-tableros`, `conector-claude`, `migracion-jira`).

## Fuera de alcance

- Comentarios, horas registradas, adjuntos, vínculos y avisos por correo (cambio `actividad-tickets`).
- Búsqueda con JQL, filtros guardados, exportación, inicio personal y tableros (cambio `busqueda-y-tableros`).
- Conector MCP, API compatible con Jira y tokens de API (cambio `conector-claude`).
- Importación desde Jira (cambio `migracion-jira`).
- Ingreso con la cuenta de Microsoft 365 o Keycloak, y permisos por proyecto.
- Docker, docker-compose y pipeline de CI.
