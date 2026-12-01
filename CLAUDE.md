# Tickets Insis — instrucciones para Claude Code

Gestor de pedidos e incidentes de Insis, pensado para reemplazar Jira. Se desarrolla con el ciclo SDD de los talleres Chaná (`/sdd-workflow`, agentes `sdd-*`, OpenSpec). Las especificaciones están en `openspec/changes/` y se implementan **en orden**, un cambio por vez:

1. `nucleo-tickets`
2. `actividad-tickets`
3. `busqueda-y-tableros`
4. `conector-claude`
5. `migracion-jira`

Un cambio empieza recién cuando el anterior está archivado (`openspec archive`).

## Stack (Stack Convencional Chaná)

| Capa | Tecnología | Detalle |
|---|---|---|
| Backend | Kotlin + Spring Boot 4.x, JDK 21 | Gradle Kotlin DSL, grupo `com.insis`, artefacto `tickets`, paquete base `com.insis.tickets` |
| Frontend | React + TypeScript + Vite, ESLint | plantilla `react-ts` |
| Base de datos | PostgreSQL 16 | en desarrollo, instalada localmente en Windows (sin Docker); en producción, en el servidor Linux |
| E2E | Playwright | carpeta `e2e/` |
| Manual | MkDocs | carpeta `docs/manual-usuario/` |
| Desarrollo | Windows + WSL2, Node 22 (nvm) | sin Docker |
| Producción | Linux con systemd (por ejemplo, Ubuntu Server 24.04), Java 21, PostgreSQL 16 | también debe funcionar en Windows |

**Desarrollo sin Docker:** no generar Docker, docker-compose ni Dockerfile, aunque una guía los mencione. PostgreSQL se instala localmente.

**Despliegue en Linux** (spec `despliegue` del cambio `nucleo-tickets`):
- Un único JAR ejecutable (`./gradlew bootJar`) que incluye el build de Vite como recursos estáticos y sirve interfaz y API en el mismo puerto. La tarea de Gradle construye el frontend antes de empaquetar.
- En producción, el frontend llama a la API con rutas relativas (misma dirección); en desarrollo, a `http://localhost:8081` (variable `VITE_API_URL`).
- Configuración externa: variables de entorno o `--spring.config.additional-location=/etc/tickets-insis/`. Nada de contraseñas en el repo ni en el JAR.
- Instalación de referencia: `/opt/tickets-insis/tickets-insis.jar`, configuración en `/etc/tickets-insis/`, adjuntos en `/var/lib/tickets-insis/adjuntos`, registros en `/var/log/tickets-insis`, usuario de sistema `tickets`.
- Entregables: `deploy/linux/tickets-insis.service` (systemd), `deploy/linux/application.properties.example`, `deploy/nginx/tickets-insis.conf` (proxy HTTPS de ejemplo) y la guía `docs/instalacion/`.
- Rutas con `java.nio.file.Path`, nunca separadores fijos; archivos de texto con fin de línea LF (`.gitattributes`).

## Puertos y conexión

- Backend: **8081** (`server.port=8081`). El 8080 lo usa el Tomcat de GeneXus: no usarlo nunca.
- Frontend: **5173** (Vite). El frontend llama al backend en `http://localhost:8081` con `credentials: 'include'`.
- CORS global en `config/WebConfig.kt` (`WebMvcConfigurer`): origen `http://localhost:5173`, métodos GET, POST, PUT, PATCH, DELETE, OPTIONS, `allowCredentials(true)`.
- Base: `jdbc:postgresql://localhost:5432/tickets`, usuario y contraseña por variables de entorno (`DB_USER`, `DB_PASSWORD`), nunca en el repo.
- Esquema de base: **migraciones versionadas desde el primer cambio** (lo exige el despliegue con datos reales), aplicadas al arrancar, con `spring.jpa.hibernate.ddl-auto=validate`. La guía del Stack Convencional usa `update` y deja las migraciones "a definir": acá no alcanza. Herramienta sugerida: Flyway; confirmar con arquitectura Chaná ([PENDIENTE DEFINIR] en `design.md` hasta entonces). `spring.jpa.show-sql=true` solo en el perfil `dev`.
- Dirección base pública (`app.base-url`, por defecto `http://localhost:8081`): la usan los enlaces de correos, OAuth y MCP.

## Estructura del repositorio

```
backend/                Spring Boot (Gradle Kotlin DSL); genera el JAR único
  src/main/kotlin/com/insis/tickets/
    config/             WebConfig, seguridad, propiedades
    <módulo>/           controller, service, repository, entity, dto por módulo funcional
  src/test/kotlin/...   pruebas unitarias y de integración
frontend/               React + TS + Vite
e2e/                    Playwright
docs/manual-usuario/    MkDocs
docs/instalacion/       guía de instalación (Linux y Windows)
deploy/linux/           unidad systemd y configuración de ejemplo
deploy/nginx/           proxy inverso de ejemplo
openspec/               config.yaml, changes/, specs/
referencia/             contrato-compatibilidad-jira.md
briefs/                 un brief por cambio
```

Módulos funcionales sugeridos (el `sdd-architect` decide en `design.md`): `auth`, `admin`, `issues`, `activity`, `search` (incluye el intérprete JQL), `notify`, `integration` (MCP, OAuth, API compatible), `importer`.

## Convenciones

- Idioma: código, nombres de clases y de tablas en inglés; textos de la interfaz, mensajes de error, comentarios de negocio y documentación en **español rioplatense formal**.
- Identidad visual: fuente Spline Sans, color principal `#008DAD`, secundario `#FFC000`, logo de Insis (SVG). Tema claro y oscuro.
- Fechas: se guardan en UTC; se muestran en `America/Montevideo`. En la API compatible, formato `2026-11-26T15:19:53.000-0300`.
- Textos enriquecidos (descripción, comentarios): se guardan en Markdown. Al mostrarlos, sanitizar (nunca ejecutar HTML ni `javascript:`).
- Contraseñas y tokens: solo hash (bcrypt o argon2 para contraseñas; SHA-256 para tokens).
- Errores de la API propia: `{ "error": "<mensaje para la persona>" }` con el código HTTP correspondiente. Los de la API compatible siguen el contrato de Jira (`errorMessages`).
- Toda decisión no cubierta por las specs se marca **[PENDIENTE DEFINIR]** en `design.md` y se pregunta (`NEEDS-INPUT`); no se inventa.

## Reglas del ciclo SDD

- Las specs de cada cambio **ya están escritas**. En los pasos `proposal` y `specs`, el `sdd-functional-analyst` las revisa contra el brief, corre `npx openspec validate <cambio> --strict` y corrige solo lo necesario, sin reescribirlas.
- `design.md` con diagramas Mermaid; `tasks.md` con cada tarea etiquetada `[backend]` o `[frontend]`.
- Cada `#### Scenario:` debe quedar cubierto por al menos una prueba (unitaria, de integración o E2E) y el `verification-report.md` debe indicar cuál.
- Cobertura mínima: **backend ≥ 80 %** (JaCoCo), **frontend ≥ 70 %** (Vitest).
- E2E con Playwright sobre los escenarios de `interfaz-web`. Ubicar elementos con `getByRole` y `getByLabel`; `data-testid` solo donde no hay rol ni etiqueta.
- Manual de usuario en `docs/manual-usuario/` (MkDocs), un capítulo por capacidad visible.
- Compatibilidad con Jira: `referencia/contrato-compatibilidad-jira.md` es la fuente de nombres, parámetros y formas de respuesta. Las marcas [PENDIENTE VERIFICAR] se resuelven capturando una respuesta real antes de cerrar el cambio `conector-claude`.

## Comandos útiles

```bash
# Backend
cd backend && ./gradlew bootRun          # levanta en 8081
cd backend && ./gradlew test jacocoTestReport
cd backend && ./gradlew bootJar          # JAR único con el frontend incluido

# Frontend
cd frontend && npm run dev               # 5173
cd frontend && npm run test -- --coverage
cd frontend && npm run lint

# E2E (con backend y frontend levantados)
cd e2e && npx playwright test

# OpenSpec
npx openspec list
npx openspec validate --all --strict
```

## Referencia funcional

Existe un prototipo funcional (v1, Node.js + MariaDB) en uso en `http://10.10.10.92:8095`. Sirve para mirar pantallas y comparar respuestas del conector, **no** como base de código: esta versión se escribe desde las specs con el stack de arriba. Cuando esté lista, reemplaza al prototipo en el mismo servidor Linux.
