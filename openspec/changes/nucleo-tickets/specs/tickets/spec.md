# Spec Delta

## Purpose

Gestionar el ciclo de vida de un ticket: alta con clave correlativa, edición con historial, cambios de estado con resolución, jerarquía de subtareas, estimaciones, seguidores y borrado.

## ADDED Requirements

### Requirement: Alta de un ticket
El sistema MUST permitir crear un ticket con proyecto, tipo y resumen (obligatorios) y, opcionalmente, descripción en Markdown, prioridad, responsable, informante, padre, etiquetas, componentes, vencimiento, inicio, estimación original y campos personalizados. El resumen MUST tener como máximo 255 caracteres. Por defecto, la prioridad MUST ser Medium y el informante, quien lo crea. El ticket MUST nacer en el estado inicial de su proyecto, con la estimación restante igual a la original.

#### Scenario: Alta completa
- **GIVEN** el proyecto `ACT` y la persona "Horacio Da Rosa"
- **WHEN** Juan crea un Pedido con resumen "Durazno – error al facturar", prioridad Highest, responsable Horacio, etiquetas `gci` y `urgente`, vencimiento 2026-12-05 y estimación "1d"
- **THEN** el ticket queda en Por Hacer, con informante y creador Juan, estimación original y restante de 8 horas

#### Scenario: Resumen vacío
- **GIVEN** el proyecto `ACT`
- **WHEN** se crea un ticket con resumen en blanco
- **THEN** el sistema rechaza el alta con el mensaje "El resumen es obligatorio."

#### Scenario: Resumen demasiado largo
- **GIVEN** el proyecto `ACT`
- **WHEN** se crea un ticket con un resumen de 256 caracteres
- **THEN** el sistema rechaza el alta con el mensaje "El resumen no puede superar los 255 caracteres."

#### Scenario: Proyecto inexistente
- **GIVEN** que no existe el proyecto `XYZ`
- **WHEN** se crea un ticket en `XYZ`
- **THEN** el sistema rechaza el alta con el mensaje "No existe el proyecto “XYZ”."

#### Scenario: Persona inexistente como responsable
- **GIVEN** el proyecto `ACT`
- **WHEN** se crea un ticket con responsable "Persona Desconocida"
- **THEN** el sistema rechaza el alta con el mensaje "No existe el usuario “Persona Desconocida”."

### Requirement: Clave correlativa por proyecto
Cada ticket MUST recibir la clave `<PROYECTO>-<número>`, donde el número es el siguiente del proyecto. Dos altas simultáneas en el mismo proyecto MUST recibir números distintos. La clave MUST NOT cambiar nunca.

#### Scenario: Siguiente número
- **GIVEN** el proyecto `ACT`, cuyo último ticket es `ACT-99`
- **WHEN** se crea un ticket en `ACT`
- **THEN** su clave es `ACT-100`

#### Scenario: Altas simultáneas
- **GIVEN** el proyecto `CT` con siguiente número 2444
- **WHEN** dos personas crean un ticket en `CT` al mismo tiempo
- **THEN** los tickets reciben `CT-2444` y `CT-2445`, sin repetir

### Requirement: Edición con historial
El sistema MUST permitir modificar resumen, descripción, prioridad, tipo, responsable, informante, padre, etiquetas, componentes, fechas, estimaciones y campos personalizados. Por cada campo que cambia MUST registrar en el historial valor anterior, valor nuevo, persona y momento, y MUST actualizar la fecha de modificación del ticket. Un campo que se guarda con el mismo valor MUST NOT generar historial. Para la descripción, el historial MUST registrar que cambió, sin copiar el texto.

#### Scenario: Cambio de prioridad
- **GIVEN** el ticket `ACT-100` con prioridad Highest
- **WHEN** Juan la cambia a Low
- **THEN** el ticket queda en Low y el historial muestra "Prioridad: Highest → Low", con Juan como autor

#### Scenario: Guardar sin cambios
- **GIVEN** el ticket `ACT-100` con prioridad Low
- **WHEN** se guarda prioridad Low
- **THEN** no se agrega ninguna entrada al historial ni cambia la fecha de modificación

#### Scenario: Vaciar un campo
- **GIVEN** el ticket `ACT-100` con vencimiento 2026-12-05
- **WHEN** se borra el vencimiento
- **THEN** el ticket queda sin vencimiento y el historial muestra "Vencimiento: 2026-12-05 → —"

### Requirement: Cambio de estado
El sistema MUST permitir pasar un ticket a cualquier estado del flujo de su proyecto. Al pasar a un estado de categoría terminado, MUST asignar la resolución "Listo" (si no tenía otra) y la fecha de resolución. Al volver a un estado que no es terminado, MUST quitar la resolución y su fecha. Cada cambio MUST registrarse en el historial y actualizar la fecha de cambio de categoría. Al cambiar de estado se MUST poder agregar un comentario en la misma operación.

#### Scenario: Terminar un ticket
- **GIVEN** el ticket `ACT-100` en En Curso
- **WHEN** se pasa a Listo
- **THEN** queda con resolución "Listo", fecha de resolución actual, y el historial muestra "Estado: En Curso → Listo"

#### Scenario: Reabrir un ticket
- **GIVEN** el ticket `ACT-100` en Listo con resolución "Listo"
- **WHEN** se pasa a En Curso
- **THEN** queda sin resolución ni fecha de resolución

#### Scenario: Mismo estado
- **GIVEN** el ticket `ACT-100` en En Curso
- **WHEN** se pide pasarlo a En Curso
- **THEN** no cambia nada ni se agrega historial

### Requirement: Jerarquía
Un ticket MUST poder tener un ticket padre. Los tipos de nivel subtarea MUST tener padre obligatoriamente. Un ticket MUST NOT ser su propio padre. El detalle de un ticket MUST incluir sus subtareas.

#### Scenario: Crear una subtarea
- **GIVEN** el ticket `ACT-77`
- **WHEN** se crea una Subtarea con padre `ACT-77`
- **THEN** la subtarea aparece entre las subtareas de `ACT-77`

#### Scenario: Subtarea sin padre
- **GIVEN** el proyecto `ACT`
- **WHEN** se crea una Subtarea sin padre
- **THEN** el sistema rechaza el alta con el mensaje "Las subtareas necesitan un ticket padre."

#### Scenario: Ticket padre de sí mismo
- **GIVEN** el ticket `ACT-77`
- **WHEN** se le asigna como padre `ACT-77`
- **THEN** el sistema rechaza el cambio con el mensaje "Un ticket no puede ser su propio padre."

### Requirement: Duraciones y estimaciones
El sistema MUST aceptar duraciones con el formato de Jira (`1w 2d 3h 30m`, con 1d = 8h y 1w = 5d) y también un número solo, que MUST interpretarse como horas (admite coma o punto decimal). Cada ticket MUST tener estimación original, estimación restante y tiempo registrado, guardados en segundos.

#### Scenario: Duración combinada
- **GIVEN** el ticket `ACT-100`
- **WHEN** se le asigna la estimación "1d 2h 30m"
- **THEN** la estimación original queda en 37.800 segundos (10,5 horas)

#### Scenario: Número solo
- **GIVEN** el ticket `ACT-100`
- **WHEN** se le asigna la estimación "1,5"
- **THEN** la estimación original queda en 5.400 segundos

#### Scenario: Duración inválida
- **GIVEN** el ticket `ACT-100`
- **WHEN** se le asigna la estimación "un rato"
- **THEN** el sistema rechaza el cambio y la estimación anterior se conserva

### Requirement: Seguidores
Quien crea el ticket, su informante y su responsable MUST quedar como seguidores. Cualquier persona MUST poder seguir o dejar de seguir un ticket. Al asignar un nuevo responsable, MUST quedar como seguidor.

#### Scenario: Seguidores iniciales
- **GIVEN** que Juan crea `ACT-100` con responsable Horacio
- **WHEN** se consultan los seguidores de `ACT-100`
- **THEN** son Juan y Horacio

#### Scenario: Dejar de seguir
- **GIVEN** que Horacio sigue `ACT-100`
- **WHEN** elige dejar de seguirlo
- **THEN** Horacio deja de figurar como seguidor

### Requirement: Borrado
Solo un administrador MUST poder borrar un ticket. Al borrarlo, sus subtareas MUST quedar sin padre y se MUST borrar todo lo que depende de él.

#### Scenario: Borrado por un administrador
- **GIVEN** el ticket `ACT-101` con la subtarea `ACT-102`
- **WHEN** un administrador borra `ACT-101`
- **THEN** `ACT-101` deja de existir y `ACT-102` queda sin padre

#### Scenario: Borrado sin permiso
- **GIVEN** la persona `nlapaz` con rol usuario
- **WHEN** intenta borrar `ACT-101`
- **THEN** el sistema responde 403 con el mensaje "Solo un administrador puede borrar tickets."

### Requirement: Fechas y zona horaria
El sistema MUST guardar los momentos en UTC y MUST presentarlos en la zona configurada (por defecto `America/Montevideo`). Las fechas sin hora (vencimiento, inicio) MUST guardarse y devolverse como `AAAA-MM-DD`, sin conversión de zona.

#### Scenario: Momento en la zona de Montevideo
- **GIVEN** un ticket creado a las 18:19:53 UTC del 26/11/2026
- **WHEN** se consulta su fecha de creación
- **THEN** se informa `2026-11-26T15:19:53.000-0300`

#### Scenario: Vencimiento sin desplazamiento
- **GIVEN** un ticket con vencimiento 2026-12-05
- **WHEN** se consulta desde cualquier zona horaria
- **THEN** se informa `2026-12-05`

### Requirement: Enlace directo
La dirección `/browse/<CLAVE>` MUST llevar al detalle del ticket, igual que en Jira.

#### Scenario: Enlace a un ticket
- **GIVEN** el ticket `ACT-99`
- **WHEN** se abre `/browse/ACT-99`
- **THEN** se muestra el detalle de `ACT-99`

#### Scenario: Clave inexistente
- **GIVEN** que no existe `ACT-9999`
- **WHEN** se abre `/browse/ACT-9999`
- **THEN** se muestra el mensaje "No existe el ticket ACT-9999."
