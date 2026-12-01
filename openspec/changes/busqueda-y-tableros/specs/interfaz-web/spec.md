# Spec Delta

## ADDED Requirements

### Requirement: Menú con búsquedas y tableros
El menú lateral MUST agregar "Mis tickets", "Buscar tickets", una sección "Filtros" con los filtros guardados propios y compartidos, y una sección "Tableros" con un acceso por proyecto activo.

#### Scenario: Filtro en el menú
- **GIVEN** el filtro compartido "CT abiertos"
- **WHEN** la persona lo elige en la sección Filtros
- **THEN** se abre Buscar tickets con esa consulta ejecutada

#### Scenario: Sin filtros
- **GIVEN** una persona sin filtros propios ni compartidos
- **WHEN** mira el menú
- **THEN** la sección Filtros muestra "Sin filtros guardados."

### Requirement: Indicadores en el inicio
La página de inicio MUST agregar indicadores con la cantidad de tickets asignados a la persona y abiertos, los vencidos, los creados en los últimos 7 días y los resueltos en los últimos 7 días. Cada indicador MUST abrir Buscar tickets con la consulta correspondiente. Además, MUST listar los tickets abiertos asignados a la persona.

#### Scenario: Abrir un indicador
- **GIVEN** la página de inicio con el indicador "Vencidos" en 3
- **WHEN** la persona lo elige
- **THEN** se abre Buscar tickets con 3 resultados y la consulta `assignee = currentUser() AND duedate < now() AND resolution is EMPTY`

#### Scenario: Indicadores en cero
- **GIVEN** una persona sin tickets asignados
- **WHEN** abre el inicio
- **THEN** los indicadores muestran 0 y la lista dice "No tiene tickets asignados abiertos."

### Requirement: Mis tickets
La pantalla "Mis tickets" MUST listar los tickets asignados a la persona, con la opción de ver solo los abiertos (por defecto) o todos, ordenados por última modificación.

#### Scenario: Ver todos
- **GIVEN** la pantalla Mis tickets con 4 abiertos y 10 cerrados
- **WHEN** la persona elige "Todos"
- **THEN** ve los 14 tickets

#### Scenario: Error al cargar
- **GIVEN** el servidor no disponible
- **WHEN** la persona abre Mis tickets
- **THEN** ve el mensaje "No se pudieron cargar los tickets. Intente nuevamente."

### Requirement: Buscar tickets
La pantalla "Buscar tickets" MUST ofrecer un modo básico (proyecto, estado, tipo, prioridad, responsable y texto) y un modo avanzado con un cuadro para escribir JQL; al pasar del básico al avanzado, la consulta MUST traducirse a JQL. Los resultados MUST mostrarse en una tabla con clave, tipo, resumen, estado, prioridad, responsable y modificado, con orden por columna y páginas de 50.

#### Scenario: Del básico al avanzado
- **GIVEN** el modo básico con proyecto `CT` y estado En Curso
- **WHEN** la persona pasa al modo avanzado
- **THEN** el cuadro muestra `project = CT AND status = "En Curso"`

#### Scenario: Ordenar por columna
- **GIVEN** resultados de una búsqueda
- **WHEN** la persona elige el encabezado "Prioridad"
- **THEN** los resultados se ordenan por prioridad y la consulta agrega `ORDER BY priority DESC`

#### Scenario: JQL inválido
- **GIVEN** el modo avanzado
- **WHEN** la persona escribe `project = ACT AND (` y busca
- **THEN** ve el mensaje de error de sintaxis bajo el cuadro y la tabla anterior no cambia

### Requirement: Guardar y exportar desde la búsqueda
Buscar tickets MUST ofrecer "Guardar filtro" (nombre y opción de compartir), "Exportar CSV" y, cuando hay un filtro abierto, "Actualizar filtro" y "Borrar filtro" para el dueño. La dirección de la página MUST incluir la consulta, para poder compartirla como enlace.

#### Scenario: Guardar filtro
- **GIVEN** una búsqueda con resultados
- **WHEN** la persona elige "Guardar filtro", escribe "Mis urgentes" y confirma
- **THEN** ve el aviso "Filtro guardado." y "Mis urgentes" en la sección Filtros del menú

#### Scenario: Compartir por enlace
- **GIVEN** la dirección de una búsqueda copiada por Juan
- **WHEN** Horacio la abre
- **THEN** ve la misma consulta ejecutada

#### Scenario: Nombre vacío
- **GIVEN** el diálogo Guardar filtro
- **WHEN** la persona confirma sin nombre
- **THEN** ve el mensaje "El nombre es obligatorio."

### Requirement: Tablero por proyecto
El tablero de un proyecto MUST mostrar una columna por estado del flujo, en su orden, con las tarjetas de los tickets (clave, tipo, resumen, prioridad y avatar del responsable). Las columnas de categoría terminado MUST mostrar solo los tickets resueltos en los últimos 14 días. Arrastrar una tarjeta a otra columna MUST cambiar su estado.

#### Scenario: Mover una tarjeta
- **GIVEN** el tablero de `ACT` con `ACT-100` en Por Hacer
- **WHEN** la persona arrastra la tarjeta a En Curso
- **THEN** `ACT-100` queda En Curso y el historial registra el cambio

#### Scenario: Falla al mover
- **GIVEN** el tablero con `ACT-100` en Por Hacer y el servidor no disponible
- **WHEN** la persona arrastra la tarjeta a En Curso
- **THEN** la tarjeta vuelve a Por Hacer y se muestra "No se pudo cambiar el estado."

### Requirement: Filtros del tablero
El tablero MUST ofrecer un filtro por texto (clave o resumen) y la opción "Solo míos", que muestra solo los tickets asignados a la persona. Elegir una tarjeta MUST abrir el detalle del ticket.

#### Scenario: Solo míos
- **GIVEN** el tablero de `CT` con tickets de varias personas
- **WHEN** la persona marca "Solo míos"
- **THEN** ve solo las tarjetas asignadas a ella

#### Scenario: Sin coincidencias
- **GIVEN** el tablero de `CT`
- **WHEN** la persona filtra por "zzz"
- **THEN** las columnas quedan vacías y se muestra "Ningún ticket coincide con el filtro."
