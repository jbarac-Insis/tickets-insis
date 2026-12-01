# Spec Delta

## Purpose

Describir lo que la persona usuaria ve y hace en la interfaz web de Tickets Insis: ingreso, estructura general, alta de pedidos, detalle del ticket, administración y perfil.

## ADDED Requirements

### Requirement: Identidad visual e idioma
La interfaz MUST estar en español rioplatense formal y MUST usar la identidad de Insis: logo de Insis, fuente Spline Sans, color principal `#008DAD` y color secundario `#FFC000`. MUST ofrecer tema claro y oscuro, y recordar la elección de cada persona en su navegador. Los mensajes de error MUST explicar qué pasó en lenguaje de la persona usuaria, sin códigos técnicos.

#### Scenario: Cambio de tema
- **GIVEN** una persona con el tema claro
- **WHEN** elige el tema oscuro y vuelve a abrir la aplicación al día siguiente
- **THEN** la aplicación se muestra con el tema oscuro

#### Scenario: Error comprensible
- **GIVEN** el formulario de alta de pedido
- **WHEN** la persona intenta crear un pedido sin resumen
- **THEN** ve el mensaje "El resumen es obligatorio." junto al formulario, sin códigos como 400 o 422

### Requirement: Pantalla de ingreso
La interfaz MUST mostrar una pantalla de ingreso con el logo de Insis, los campos "Usuario o correo" y "Contraseña", el botón "Ingresar" y la aclaración de que la contraseña la restablece un administrador. Toda pantalla pedida sin sesión MUST llevar a esta pantalla.

#### Scenario: Ingreso exitoso
- **GIVEN** la pantalla de ingreso
- **WHEN** la persona completa usuario y contraseña correctos y elige "Ingresar"
- **THEN** ve la página de inicio con su nombre en el saludo

#### Scenario: Ingreso fallido
- **GIVEN** la pantalla de ingreso
- **WHEN** la persona completa una contraseña incorrecta
- **THEN** ve el mensaje "Usuario o contraseña incorrectos." y sigue en la pantalla de ingreso

### Requirement: Estructura general
Con la sesión iniciada, la interfaz MUST mostrar una barra superior con el logo, el nombre de la aplicación, un cuadro de búsqueda rápida, el botón "Crear", el selector de tema y el menú de la persona (con su nombre, "Mi perfil", "Administración" si es administrador, y "Cerrar sesión"), y un menú lateral con Inicio, Nuevo pedido y, para administradores, "Configuración". En pantallas angostas, el menú lateral MUST pasar a una barra horizontal.

#### Scenario: Menú de un administrador
- **GIVEN** un administrador con la sesión iniciada
- **WHEN** abre el menú de su persona
- **THEN** ve "Mi perfil", "Administración" y "Cerrar sesión"

#### Scenario: Menú de un usuario
- **GIVEN** una persona con rol usuario
- **WHEN** mira el menú lateral
- **THEN** no ve la sección de configuración

#### Scenario: Búsqueda rápida por clave
- **GIVEN** la barra superior
- **WHEN** la persona escribe `act-99` en la búsqueda rápida y confirma
- **THEN** se abre el detalle de `ACT-99`

#### Scenario: Clave inexistente en la búsqueda rápida
- **GIVEN** la barra superior
- **WHEN** la persona escribe `ACT-99999`, que no existe, y confirma
- **THEN** ve el mensaje "No existe el ticket ACT-99999."

### Requirement: Página de inicio
La página de inicio MUST saludar a la persona por su nombre según la hora ("Buen día", "Buenas tardes" o "Buenas noches"), ofrecer el botón "Nuevo pedido" y listar los 10 tickets modificados más recientemente, con clave, resumen y estado. El cambio `busqueda-y-tableros` amplía esta página con indicadores.

#### Scenario: Inicio
- **GIVEN** la persona "Juan Barac" y tickets modificados hoy
- **WHEN** ingresa a la aplicación a las 10:00
- **THEN** ve "Buen día, Juan" y los 10 tickets modificados más recientemente

#### Scenario: Sin tickets
- **GIVEN** una base sin tickets
- **WHEN** la persona ingresa
- **THEN** ve el mensaje "Todavía no hay tickets." y el botón "Nuevo pedido"

### Requirement: Alta de pedido
La interfaz MUST ofrecer un formulario de alta con proyecto, tipo (solo los del proyecto elegido; "Pedido" preseleccionado si existe), prioridad (Media por defecto), resumen, descripción (con la indicación de que admite Markdown), responsable, informante (la persona, por defecto), vencimiento, inicio, estimación, etiquetas separadas por coma, padre y una sección plegable "Más campos" con los campos personalizados activos.

#### Scenario: Crear un pedido
- **GIVEN** el formulario de alta con el proyecto `ACT`
- **WHEN** la persona completa el resumen "Instalar ambiente de testing" y elige "Crear"
- **THEN** ve el aviso "ACT-100 creado." y el detalle de `ACT-100`

#### Scenario: Crear una subtarea desde el padre
- **GIVEN** el detalle de `ACT-77`
- **WHEN** la persona elige "Crear subtarea"
- **THEN** el formulario se abre con el proyecto `ACT`, el padre `ACT-77` y solo los tipos de nivel subtarea

#### Scenario: Error de validación
- **GIVEN** el formulario de alta
- **WHEN** la persona elige "Crear" con el resumen vacío
- **THEN** el formulario no se envía y se marca el resumen como obligatorio

### Requirement: Comportamiento después del alta
Al crear, la interfaz MUST abrir el detalle del ticket nuevo e informar su clave. MUST recordar el último proyecto usado por cada persona para preseleccionarlo, y MUST ofrecer la opción "Crear otro a continuación", que deja el formulario vacío con el mismo proyecto en lugar de abrir el detalle.

#### Scenario: Crear otro a continuación
- **GIVEN** el formulario con "Crear otro a continuación" marcado
- **WHEN** la persona crea un pedido
- **THEN** ve el aviso con la clave creada y el formulario vacío, con el mismo proyecto

#### Scenario: Último proyecto usado
- **GIVEN** una persona que creó su último pedido en `CT`
- **WHEN** abre el formulario de alta al día siguiente
- **THEN** el proyecto preseleccionado es `CT`

#### Scenario: Falla al crear
- **GIVEN** el formulario completo y el servidor no disponible
- **WHEN** la persona elige "Crear"
- **THEN** ve el mensaje "No se pudo crear el pedido. Intente nuevamente." y conserva lo escrito

### Requirement: Detalle del ticket
El detalle MUST mostrar la ruta de navegación (proyecto, padre si tiene, clave); el tipo, la clave y el resumen; las acciones disponibles; la descripción renderizada desde Markdown; las subtareas con cuántas están terminadas; y las fechas de creación y modificación. La descripción MUST mostrarse sin ejecutar código y las claves de tickets mencionadas MUST ser enlaces a su detalle.

#### Scenario: Editar el resumen en el lugar
- **GIVEN** el detalle de `ACT-100`
- **WHEN** la persona hace clic en el resumen, lo modifica y elige "Guardar"
- **THEN** ve el aviso "Resumen actualizado." y el resumen nuevo

#### Scenario: Descripción segura
- **GIVEN** un ticket cuya descripción contiene `<script>alert(1)</script>` y un enlace `[x](javascript:alert(1))`
- **WHEN** se muestra el detalle
- **THEN** no se ejecuta ningún código, el texto se ve como texto y el enlace no es navegable

#### Scenario: Referencias a otros tickets
- **GIVEN** una descripción que menciona `CT-2334`
- **WHEN** se muestra el detalle
- **THEN** `CT-2334` aparece como enlace al detalle de ese ticket

#### Scenario: Ticket inexistente
- **GIVEN** la dirección `/browse/ACT-99999`, que no existe
- **WHEN** la persona la abre
- **THEN** ve el mensaje "No existe el ticket ACT-99999."

### Requirement: Estado y detalles editables
El detalle MUST ofrecer un selector de estado con los estados del flujo del proyecto y un panel de detalles editables: responsable (con la acción "Asignarme"), informante, prioridad, tipo, vencimiento, inicio, etiquetas, padre, estimación y tiempo registrado. Los campos personalizados con valor MUST mostrarse siempre y los vacíos, plegados. Un vencimiento pasado en un ticket abierto MUST destacarse.

#### Scenario: Cambiar el estado
- **GIVEN** el detalle de `ACT-100` en Por Hacer
- **WHEN** la persona elige En Curso en el selector de estado
- **THEN** ve el aviso "Estado actualizado." y el selector muestra En Curso con el color de la categoría en curso

#### Scenario: Asignarse un ticket
- **GIVEN** el detalle de `ACT-100` sin responsable
- **WHEN** la persona elige "Asignarme"
- **THEN** ve el aviso "Asignado a usted." y su nombre como responsable

#### Scenario: Ticket vencido
- **GIVEN** el detalle de un ticket abierto con vencimiento de ayer
- **WHEN** se muestra el campo vencimiento
- **THEN** se ve destacado como vencido

#### Scenario: Valor inválido
- **GIVEN** el detalle de `ACT-100`
- **WHEN** la persona escribe "mucho" como estimación
- **THEN** ve el mensaje "Indique la estimación como duración (ej.: 2h 30m)." y el valor anterior se mantiene

### Requirement: Configuración de personas y proyectos
Para administradores, la interfaz MUST ofrecer una sección "Configuración" con pestañas. La pestaña Personas MUST listar con búsqueda por nombre o correo, permitir alta y edición (nombre, correo, rol, nueva contraseña, activa) y mostrar el `accountId`. La pestaña Proyectos MUST listar clave, nombre, responsable, flujo y tipos, y permitir alta y edición con los estados marcables y ordenables (subir y bajar), uno marcado como inicial, y los tipos.

#### Scenario: Ordenar el flujo de un proyecto
- **GIVEN** la edición del proyecto `ACT` con el flujo Por Hacer, En Curso, Listo
- **WHEN** el administrador marca Pendiente, lo sube hasta quedar después de En Curso y guarda
- **THEN** el flujo de `ACT` queda Por Hacer, En Curso, Pendiente, Listo

#### Scenario: Buscar una persona
- **GIVEN** la pestaña Personas con 25 personas
- **WHEN** el administrador escribe "bolo"
- **THEN** la lista muestra solo a "Alejandro Bologna Maisonneuve"

#### Scenario: Clave de proyecto repetida
- **GIVEN** el proyecto `ACT` existente
- **WHEN** el administrador crea otro proyecto con clave `ACT`
- **THEN** ve el mensaje "Ya existe un proyecto con la clave ACT."

### Requirement: Configuración de catálogos y campos
La sección "Configuración" MUST incluir además las pestañas "Estados y tipos" (estados, tipos de ticket, prioridades y tipos de vínculo, con alta y edición), "Campos" (lista con nombre, tipo, opciones y clave para consultas; alta y edición, con las opciones una por línea) e "Importaciones" (vacía hasta el cambio `migracion-jira`).

#### Scenario: Agregar una opción a un campo
- **GIVEN** el campo personalizado "Área" de tipo lista con las opciones Desarrollo y Soporte
- **WHEN** el administrador agrega la línea "Consultoría" y guarda
- **THEN** "Consultoría" aparece como opción del campo en el alta de pedido

#### Scenario: Estado sin nombre
- **GIVEN** la pestaña Estados y tipos
- **WHEN** el administrador guarda un estado nuevo sin nombre
- **THEN** ve el mensaje "El nombre es obligatorio."

### Requirement: Perfil
La interfaz MUST ofrecer una pantalla "Mi perfil" donde la persona cambia su contraseña.

#### Scenario: Cambio de contraseña desde el perfil
- **GIVEN** la pantalla Mi perfil
- **WHEN** la persona completa la contraseña actual correcta y una nueva de 8 caracteres o más
- **THEN** ve el aviso "Contraseña cambiada."

#### Scenario: Contraseña actual incorrecta
- **GIVEN** la pantalla Mi perfil
- **WHEN** la persona completa una contraseña actual incorrecta
- **THEN** ve el mensaje "La contraseña actual no es correcta." y la contraseña no cambia

### Requirement: Preparada para pruebas automatizadas
Cada control interactivo MUST tener un rol y un nombre accesibles (etiqueta, texto o `aria-label`). Los elementos clave que no tengan rol ni etiqueta utilizables (tarjetas, indicadores, avisos) MUST tener un `data-testid` estable.

#### Scenario: Ubicar controles por su etiqueta
- **GIVEN** el formulario de alta
- **WHEN** una prueba automatizada busca el campo por la etiqueta "Resumen" y el botón por el nombre "Crear"
- **THEN** encuentra ambos sin usar selectores de estilo

#### Scenario: Aviso efímero
- **GIVEN** el detalle de un ticket
- **WHEN** una prueba cambia el estado y busca el aviso de confirmación
- **THEN** lo encuentra por un `data-testid` estable, sin depender del texto ni de clases de estilo
