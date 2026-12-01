# Spec Delta

## Purpose

Permitir que un administrador configure Tickets Insis: personas, proyectos con su flujo de estados y sus tipos de ticket, catálogos y campos personalizados.

## ADDED Requirements

### Requirement: Personas
El sistema MUST permitir que un administrador dé de alta y modifique personas con nombre, correo, nombre de usuario, rol, estado activo o inactivo y contraseña. Cada persona MUST tener un identificador estable (`accountId`): las creadas en la aplicación reciben `local:<uuid>` y las importadas conservan el de Jira. El correo y el nombre de usuario MUST ser únicos.

#### Scenario: Alta de una persona
- **GIVEN** un administrador
- **WHEN** da de alta a "Nico Lapaz", correo `nlapaz@insis.com.uy`, rol usuario y contraseña `Clave-2026`
- **THEN** la persona queda activa, con un `accountId` que empieza con `local:`, y puede ingresar

#### Scenario: Correo repetido
- **GIVEN** que ya existe una persona con correo `nlapaz@insis.com.uy`
- **WHEN** un administrador da de alta otra con el mismo correo
- **THEN** el sistema rechaza el alta con el mensaje "Ya existe un registro con ese valor."

#### Scenario: Asignar contraseña a una persona importada
- **GIVEN** la persona "Horacio Da Rosa", importada de Jira, sin contraseña
- **WHEN** un administrador le asigna correo y contraseña
- **THEN** la persona puede ingresar y conserva su `accountId` de Jira

#### Scenario: Un administrador no se quita su propio acceso
- **GIVEN** el administrador `jbarac`
- **WHEN** intenta cambiarse a sí mismo el rol a usuario o marcarse inactivo
- **THEN** el sistema rechaza el cambio con el mensaje "No puede quitarse a sí mismo el acceso de administrador."

### Requirement: Proyectos
El sistema MUST permitir que un administrador cree proyectos con clave, nombre, descripción y responsable, y que los modifique o archive. La clave MUST empezar con una letra mayúscula, tener entre 2 y 20 caracteres entre letras mayúsculas, números y guion bajo, y ser única. La clave MUST NOT cambiarse después de creada.

#### Scenario: Alta de un proyecto
- **GIVEN** un administrador
- **WHEN** crea el proyecto con clave `act` y nombre "Apoyo CT"
- **THEN** el proyecto queda creado con la clave `ACT`

#### Scenario: Clave inválida
- **GIVEN** un administrador
- **WHEN** crea un proyecto con clave `1CT`
- **THEN** el sistema rechaza el alta con el mensaje "La clave debe empezar con letra y tener de 2 a 20 letras o números."

#### Scenario: Clave repetida
- **GIVEN** que existe el proyecto `ACT`
- **WHEN** un administrador crea otro proyecto con clave `ACT`
- **THEN** el sistema rechaza el alta con el mensaje "Ya existe un proyecto con esa clave."

#### Scenario: Proyecto archivado
- **GIVEN** el proyecto `PRU`, archivado
- **WHEN** alguien intenta crear un ticket en `PRU`
- **THEN** el sistema rechaza el alta con el mensaje "El proyecto está archivado." y el proyecto no aparece en la lista para crear pedidos

### Requirement: Flujo de estados por proyecto
El sistema MUST permitir definir, para cada proyecto, la lista ordenada de estados que usa y cuál es el inicial. Si un proyecto no tiene estados definidos, MUST usar todos los estados, ordenados por categoría (por hacer, en curso, terminado). Si no se marca un estado inicial, MUST usarse el primero de la lista.

#### Scenario: Flujo definido
- **GIVEN** el proyecto `ACT` con el flujo Por Hacer (inicial), En Curso, Pendiente, Listo
- **WHEN** se crea un ticket en `ACT`
- **THEN** el ticket nace en el estado Por Hacer

#### Scenario: Estado fuera del flujo
- **GIVEN** el flujo anterior, que no incluye Validación
- **WHEN** alguien intenta pasar un ticket de `ACT` a Validación
- **THEN** el sistema rechaza el cambio con el mensaje "No existe el estado (en este proyecto) “Validación”."

#### Scenario: Proyecto sin flujo
- **GIVEN** el proyecto `CH` sin estados definidos
- **WHEN** se consultan los estados posibles de un ticket de `CH`
- **THEN** aparecen todos los estados, primero los de categoría por hacer, después los de en curso y al final los de terminado

### Requirement: Tipos de ticket por proyecto
El sistema MUST permitir definir qué tipos de ticket usa cada proyecto. Si un proyecto no tiene tipos definidos, MUST permitir todos.

#### Scenario: Tipos restringidos
- **GIVEN** el proyecto `ACT` con los tipos Pedido, Epic y Subtarea
- **WHEN** se abre el alta de un ticket en `ACT`
- **THEN** solo se ofrecen Pedido y Epic, y Subtarea solo al crear una subtarea

#### Scenario: Tipo inexistente
- **GIVEN** el proyecto `ACT`
- **WHEN** se crea un ticket con el tipo "Historia", que no existe
- **THEN** el sistema rechaza el alta con el mensaje "No existe el tipo “Historia”."

### Requirement: Catálogos
El sistema MUST permitir que un administrador mantenga:
- Estados, cada uno con una categoría: por hacer (`new`), en curso (`indeterminate`) o terminado (`done`).
- Tipos de ticket, con nivel (épica = 1, estándar = 0, subtarea = -1) y color.
- Prioridades, con orden (1 = la más alta) y color.
- Tipos de vínculo, con nombre, texto saliente y texto entrante.
Los nombres MUST ser únicos dentro de cada catálogo.

#### Scenario: Nuevo estado
- **GIVEN** un administrador
- **WHEN** crea el estado "En prueba" con categoría en curso
- **THEN** el estado queda disponible para agregarlo al flujo de los proyectos

#### Scenario: Nombre repetido
- **GIVEN** que existe el estado "Listo"
- **WHEN** un administrador crea otro estado "Listo"
- **THEN** el sistema rechaza el alta con el mensaje "Ya existe un registro con ese valor."

### Requirement: Datos iniciales
La base nueva MUST incluir:
- Estados: Por Hacer (por hacer); En Curso, Pendiente y Validación (en curso); Listo y Desestimada (terminado).
- Prioridades: Highest, High, Medium, Low y Lowest, mostradas como Muy alta, Alta, Media, Baja y Muy baja.
- Tipos: Epica (épica), Tarea, Pedido y Error (estándar), Subtarea (subtarea).
- Tipos de vínculo: Blocks (bloquea a / es bloqueado por), Relates (se relaciona con), Duplicate (duplica a / es duplicado por) y Cloners (clona a / clonado por).

#### Scenario: Base nueva
- **GIVEN** una base vacía
- **WHEN** la aplicación arranca por primera vez
- **THEN** los catálogos contienen exactamente los valores iniciales

#### Scenario: Base existente
- **GIVEN** una base con un estado "En prueba" agregado por un administrador
- **WHEN** la aplicación vuelve a arrancar
- **THEN** los catálogos no se duplican y "En prueba" sigue existiendo

### Requirement: Campos personalizados
El sistema MUST permitir que un administrador cree campos personalizados de los tipos texto, texto largo, número, fecha, lista, lista múltiple, persona, enlace y etiquetas, y que los renombre, les cambie las opciones o los desactive. Cada campo MUST tener una clave estable con el formato `customfield_<número>`: los importados conservan la de Jira y los nuevos reciben un número desde 90000 en adelante. También MUST existir el tipo fecha y hora, solo para campos importados.

#### Scenario: Campo de lista
- **GIVEN** un administrador
- **WHEN** crea el campo "Fase", de tipo lista, con las opciones Implementación y Estabilización
- **THEN** el campo queda disponible en los tickets con clave `customfield_9xxxx` y esas dos opciones

#### Scenario: Valor fuera de las opciones
- **GIVEN** el campo "Fase" con las opciones Implementación y Estabilización
- **WHEN** se guarda un ticket con Fase = "Desarrollo"
- **THEN** el sistema rechaza el cambio con el mensaje "“Desarrollo” no es una opción válida para Fase."

#### Scenario: Campo desactivado
- **GIVEN** el campo "Importancia" desactivado
- **WHEN** se abre un ticket que tiene un valor en "Importancia"
- **THEN** el campo no se ofrece para editar ni para crear, y el valor guardado se conserva

#### Scenario: Tipo inválido
- **GIVEN** un administrador
- **WHEN** crea un campo de tipo "moneda"
- **THEN** el sistema rechaza el alta con el mensaje "Tipo de campo inválido."
