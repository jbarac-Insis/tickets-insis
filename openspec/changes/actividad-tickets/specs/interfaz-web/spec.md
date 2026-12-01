# Spec Delta

## ADDED Requirements

### Requirement: Pestaña Comentarios
El detalle del ticket MUST mostrar las pestañas "Comentarios", "Horas" e "Historial", cada una con su cantidad. En Comentarios, cada comentario MUST mostrar avatar, autor, antigüedad ("hace 2 h") y su texto renderizado desde Markdown, con "Editar" y "Borrar" solo en los propios (en todos, para un administrador), y un cuadro para comentar que avisa que se notifica a los involucrados.

#### Scenario: Comentar
- **GIVEN** el detalle de `ACT-100`
- **WHEN** la persona escribe "Ya lo estoy mirando" y elige "Comentar"
- **THEN** ve el aviso "Comentario agregado." y el comentario al final de la pestaña Comentarios

#### Scenario: Confirmar antes de borrar
- **GIVEN** un comentario propio
- **WHEN** la persona elige "Borrar"
- **THEN** se le pide confirmación antes de borrarlo

#### Scenario: Comentario ajeno
- **GIVEN** un comentario de otra persona y una persona con rol usuario
- **WHEN** mira ese comentario
- **THEN** no ve las acciones "Editar" ni "Borrar"

### Requirement: Pestañas Horas e Historial
La pestaña Horas MUST mostrar una tabla con persona, fecha y hora, tiempo y detalle, del registro más reciente al más antiguo, con el total, "Borrar" en los registros propios y el botón "Registrar horas". La pestaña Historial MUST mostrar cada cambio con autor, campo, valor anterior tachado y valor nuevo.

#### Scenario: Registrar horas
- **GIVEN** el detalle de `ACT-100`
- **WHEN** la persona elige "Registrar horas", completa "1,5", la fecha y el detalle, y confirma
- **THEN** ve el aviso "Horas registradas.", la pestaña Horas con el registro nuevo y el tiempo registrado actualizado en los detalles

#### Scenario: Tiempo inválido
- **GIVEN** el diálogo Registrar horas
- **WHEN** la persona completa "mucho" y confirma
- **THEN** ve el mensaje "Indique el tiempo trabajado (ej.: 2h 30m)." y el diálogo sigue abierto

### Requirement: Acciones de actividad
Las acciones del encabezado del detalle MUST incluir "Comentar" (lleva al cuadro de comentario), "Registrar horas", "Adjuntar", "Vincular" y "Seguir" o "Dejar de seguir", según la persona siga o no el ticket.

#### Scenario: Seguir un ticket
- **GIVEN** el detalle de `ACT-100`, que la persona no sigue
- **WHEN** elige "Seguir"
- **THEN** ve el aviso "Ahora sigue este ticket." y la acción cambia a "Dejar de seguir"

#### Scenario: Comentar desde el encabezado
- **GIVEN** el detalle de `ACT-100` con la pestaña Historial abierta
- **WHEN** la persona elige "Comentar"
- **THEN** se abre la pestaña Comentarios con el foco en el cuadro de comentario

### Requirement: Adjuntar archivos
El detalle del ticket MUST mostrar la lista de adjuntos y una zona para adjuntar que acepte arrastrar archivos, elegirlos con un clic o pegar una captura con Ctrl+V. El formulario de alta de pedido MUST ofrecer la misma zona; los archivos elegidos se MUST listar con la opción de quitarlos antes de crear, y se MUST subir al crear el ticket. Las capturas pegadas MUST recibir un nombre con el formato `captura-<fecha y hora>.png`.

#### Scenario: Pegar una captura en el alta
- **GIVEN** el formulario de alta con una captura de pantalla copiada
- **WHEN** la persona pega con Ctrl+V y crea el pedido
- **THEN** el ticket nuevo tiene un adjunto `captura-<fecha y hora>.png`

#### Scenario: Arrastrar un archivo al detalle
- **GIVEN** el detalle de `ACT-100`
- **WHEN** la persona arrastra `log.txt` a la zona de adjuntos
- **THEN** ve el aviso "Adjunto agregado." y `log.txt` en la lista

#### Scenario: Quitar un archivo antes de crear
- **GIVEN** el formulario de alta con dos archivos elegidos
- **WHEN** la persona quita uno y crea el pedido
- **THEN** el ticket tiene un solo adjunto

### Requirement: Vincular desde la interfaz
La acción "Vincular" MUST abrir un diálogo con la relación ("bloquea a", "es bloqueado por", "se relaciona con", etc., según los tipos de vínculo) y la clave del otro ticket. Los vínculos MUST mostrarse en una sección "Tickets vinculados" con la relación, la clave, el resumen, el estado y la acción "Quitar".

#### Scenario: Vincular desde el detalle
- **GIVEN** el detalle de `ACT-1`
- **WHEN** la persona elige "Vincular", la relación "bloquea a" y la clave `ct-1`
- **THEN** la sección Tickets vinculados muestra "bloquea a CT-1" con su resumen y estado

#### Scenario: Clave inexistente
- **GIVEN** el diálogo de vínculo
- **WHEN** la persona indica `CT-9999`, que no existe
- **THEN** ve el mensaje "No existe el ticket CT-9999." y no se crea el vínculo
