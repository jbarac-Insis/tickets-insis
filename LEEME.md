# Tickets Insis — especificaciones para el Stack Chaná

Este paquete tiene todo lo necesario para generar Tickets Insis con el **Stack Convencional Chaná** (Kotlin + Spring Boot, React + TypeScript + Vite, PostgreSQL) usando el ciclo SDD de los talleres: `/sdd-workflow`, los agentes `sdd-*` y OpenSpec.

El desarrollo se hace en Windows (con WSL2 para las herramientas) y PostgreSQL instalado localmente, sin Docker. La aplicación se despliega en un servidor Linux con Java 21 y PostgreSQL 16, como un único JAR instalado como servicio systemd (también puede instalarse en Windows).

## Contenido

| Ruta | Qué es |
|---|---|
| `CLAUDE.md` | Reglas del proyecto para Claude Code: stack, puertos (8081 y 5173), despliegue en Linux, estructura, convenciones, cobertura, Playwright, MkDocs. |
| `openspec/config.yaml` | Contexto y reglas de OpenSpec para este proyecto. |
| `openspec/changes/` | Los cinco cambios, cada uno con `proposal.md` y `specs/` validados con `openspec validate --strict`. |
| `referencia/contrato-compatibilidad-jira.md` | Herramientas MCP, parámetros, formas de respuesta y API REST que hacen que Claude use Tickets Insis como si fuera Jira. |
| `briefs/` | Un brief por cambio (Plantilla 1 del Taller 5), listo para `/sdd-workflow`. |

## Los cinco cambios

| # | Cambio | Capabilities | Resultado |
|---|---|---|---|
| 1 | `nucleo-tickets` | autenticacion, administracion, tickets, interfaz-web, despliegue | Ingreso, personas, proyectos, flujos, alta y detalle de tickets, más el JAR único, migraciones, servicio systemd y guía de instalación para Linux. Ya se puede instalar y usar. |
| 2 | `actividad-tickets` | actividad, avisos-correo, interfaz-web | Comentarios, horas, adjuntos (con Ctrl+V), vínculos, historial, avisos por correo. |
| 3 | `busqueda-y-tableros` | busqueda-jql, interfaz-web | JQL compatible con los artefactos, filtros guardados, CSV, tablero kanban. |
| 4 | `conector-claude` | acceso-programatico, conector-mcp, api-compatible-jira, interfaz-web | Claude y Claude Code usan Tickets Insis como si fuera Jira. |
| 5 | `migracion-jira` | importacion-jira, interfaz-web | Importación completa e incremental del Jira de Insis, con las mismas claves. |

Se implementan en ese orden: cada uno supone archivados los anteriores. Los pasos `design` y `tasks` no vienen escritos a propósito: los genera el `sdd-architect` en cada corrida, con el código que ya exista.

## Cómo usarlo

### 1. Preparar el repositorio

1. Crear el repositorio `tickets-insis` y copiar dentro el contenido de este paquete.
2. Copiar la carpeta `.claude/` de `ia-tools-v2` (skill `/sdd-workflow`, agentes `sdd-*`, hooks y `settings.json`), como en el Taller 5.
3. Instalar OpenSpec en el proyecto y agregar sus comandos para Claude:
   ```bash
   npm install --save-dev @fission-ai/openspec
   npx openspec init --tools claude
   ```
   Si pregunta por la configuración existente, conservar el `openspec/config.yaml` del paquete.
4. Verificar:
   ```bash
   npx openspec list               # muestra los cinco cambios
   npx openspec validate --all --strict
   ```
5. Tener instalado lo del Stack Convencional: JDK 21, Node 22 (nvm), PostgreSQL 16 con una base `tickets` y las variables `DB_USER` y `DB_PASSWORD`.

Para instalar en el servidor Linux, al terminar el primer cambio queda la guía en `docs/instalacion/` y los archivos de ejemplo en `deploy/`.

### 2. Generar la aplicación, cambio por cambio

```
/sdd-workflow briefs/01-nucleo-tickets.md
```

El coordinador recorre los pasos `proposal` → `specs` → `design` → `backend` → `frontend` → `qa` → `review` → `docs`, pidiendo aprobación en cada uno. En `proposal` y `specs` el analista **revisa y valida** las specs del paquete, no las reescribe. Al terminar, el cambio se archiva y se sigue con el siguiente brief:

```
/sdd-workflow briefs/02-actividad-tickets.md
/sdd-workflow briefs/03-busqueda-y-tableros.md
/sdd-workflow briefs/04-conector-claude.md
/sdd-workflow briefs/05-migracion-jira.md
```

Alternativa sin el workflow (como en el Taller 4): `/opsx:apply <cambio>` después de generar `design.md` y `tasks.md`.

Si una corrida se corta: `/sdd-workflow status` y `/sdd-workflow continuá`.

## Demostración: desarrollar tomando los tickets de Tickets Insis

La idea es mostrar que el ciclo de desarrollo puede **generar y tomar tickets** de Tickets Insis igual que hoy lo hace con Jira. Se puede hacer ya con el prototipo v1 (`http://10.10.10.92:8095`), que tiene el conector MCP con los nombres de herramientas de Atlassian.

1. En Tickets Insis v1: crear el proyecto `TKT` y, en **Mi perfil → Tokens de API**, crear un token.
2. En la terminal del repositorio:
   ```bash
   claude mcp add --transport http tickets-insis http://10.10.10.92:8095/mcp --header "Authorization: Bearer <token>"
   ```
3. **Generar tickets** desde Claude Code:
   > Creá en el proyecto TKT de tickets-insis una historia de usuario por cada archivo de `briefs/`, con el título del cambio como resumen y el brief como descripción.

   Claude usa `createJiraIssue`, igual que con Jira. Quedan `TKT-1` a `TKT-5`.
4. **Tomar un ticket como fuente** del desarrollo:
   > /sdd-workflow Tomá la historia TKT-1 de tickets-insis como brief.

   Claude usa `getJiraIssue`. Durante el ciclo se puede pedir que comente el avance (`addCommentToJiraIssue`), registre horas (`addWorklogToJiraIssue`) y pase la historia a Listo al cerrar (`transitionJiraIssue`).

Los agentes del ciclo Chaná completo usan los nombres de `mcp-atlassian` (`jira_get_issue`, `jira_create_issue`, etc.). El cambio `conector-claude` agrega esos nombres en la versión Chaná, así que, una vez generada, alcanza con cambiar la dirección del servidor MCP del proyecto para que el intake, el PR y el cierre del ciclo trabajen contra Tickets Insis.

## Respuesta a las dudas de Dirección

| Duda | Respuesta |
|---|---|
| Jira es robusto y tiene buen soporte y desarrollo. | Tickets Insis cubre solo lo que Insis usa hoy (almacenar y atender pedidos e incidentes, y alimentar los artefactos). Al desarrollarse con el stack Chaná, lo mantiene el mismo equipo, con las mismas herramientas, pruebas (cobertura 80 % / 70 %, E2E) y documentación que el resto de los productos nuevos. Los datos quedan en un PostgreSQL propio. |
| Ya desarrollamos con Claude Code generando y tomando Jiras. | El conector de Tickets Insis responde a los mismos nombres de herramientas y con la misma forma de respuesta que Jira (Atlassian Rovo para los artefactos, `mcp-atlassian` para el ciclo Chaná). El cambio en el flujo de trabajo es la dirección del servidor MCP. La demostración de arriba lo muestra con el prototipo. |
| Si se hace con el stack de Insis, podría ser. | Este paquete es exactamente eso: las especificaciones para generarlo con Kotlin + Spring Boot, React + TypeScript y PostgreSQL, con el ciclo SDD que ya se enseñó en los talleres. Además, es un caso real y acotado para practicar el ciclo Chaná de punta a punta. |

## Pendientes declarados

- **Herramienta de migraciones**: el Stack Convencional la deja "a definir". El despliegue exige migraciones versionadas desde el primer cambio; la sugerida es Flyway, a confirmar con arquitectura Chaná.
- **Servidor de producción**: se asumió Linux con systemd (por ejemplo, el mismo servidor del prototipo) y nginx o Apache delante si se publica con HTTPS.
- **Forma exacta de las respuestas de `mcp-atlassian`**: marcada [PENDIENTE VERIFICAR] en el contrato; se confirma capturando una respuesta real antes de cerrar el cambio 4.
- **Compatibilidad de `mcp-atlassian` apuntando por `JIRA_URL`** (sin el conector propio): [PENDIENTE DEFINIR].
