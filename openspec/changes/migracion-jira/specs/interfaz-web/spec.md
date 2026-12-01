# Spec Delta

## ADDED Requirements

### Requirement: Pestaña Importaciones
La pestaña Importaciones de Configuración MUST listar las ejecuciones de la más reciente a la más antigua, con inicio, duración, quién la ejecutó, origen, proyectos, cantidades y estado con color. Elegir una ejecución MUST mostrar su detalle con la lista de errores. La pestaña MUST indicar el comando para ejecutar una importación y MUST NOT ejecutarla desde la interfaz.

#### Scenario: Ver errores de una ejecución
- **GIVEN** una ejecución "con errores" con 2 tickets fallidos
- **WHEN** el administrador la elige
- **THEN** ve las claves `CT-15` y `CT-88` con el motivo de cada error

#### Scenario: Sin ejecuciones
- **GIVEN** una base sin importaciones
- **WHEN** el administrador abre la pestaña
- **THEN** ve "Todavía no se importaron datos de Jira." y el comando para hacerlo

### Requirement: Enlace al original en Jira
El detalle de un ticket importado MUST mostrar el enlace "Ver en Jira" a su dirección original, y los adjuntos no descargados MUST indicar que se abren en Jira.

#### Scenario: Enlace al original
- **GIVEN** el ticket importado `CT-2334`
- **WHEN** la persona abre su detalle
- **THEN** ve el enlace "Ver en Jira" a `https://insis.atlassian.net/browse/CT-2334`

#### Scenario: Ticket creado en Tickets Insis
- **GIVEN** un ticket creado en la aplicación
- **WHEN** la persona abre su detalle
- **THEN** no ve el enlace "Ver en Jira"
