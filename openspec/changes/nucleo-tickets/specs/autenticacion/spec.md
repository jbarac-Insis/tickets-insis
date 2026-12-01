# Spec Delta

## Purpose

Controlar quién usa Tickets Insis: ingreso con usuarios propios de la aplicación, sesiones, contraseñas y roles, y protección de las operaciones que modifican datos.

## ADDED Requirements

### Requirement: Ingreso con usuario o correo
El sistema MUST permitir ingresar con el nombre de usuario o el correo de la persona, más su contraseña. El mensaje de error MUST ser el mismo para un usuario inexistente que para una contraseña incorrecta.

#### Scenario: Ingreso correcto con el correo
- **GIVEN** la persona activa "Juan Barac", con correo `jbarac@insis.com.uy` y contraseña `Clave-2026`
- **WHEN** ingresa `jbarac@insis.com.uy` y `Clave-2026`
- **THEN** el sistema inicia la sesión y muestra la página de inicio

#### Scenario: Ingreso correcto con el nombre de usuario
- **GIVEN** la misma persona, con nombre de usuario `jbarac`
- **WHEN** ingresa `jbarac` y `Clave-2026`
- **THEN** el sistema inicia la sesión

#### Scenario: Contraseña incorrecta
- **GIVEN** la persona `jbarac`
- **WHEN** ingresa `jbarac` y `otra-clave`
- **THEN** el sistema rechaza el ingreso con el mensaje "Usuario o contraseña incorrectos." y no inicia sesión

#### Scenario: Persona inactiva
- **GIVEN** la persona `nlapaz`, marcada como inactiva
- **WHEN** ingresa su usuario y su contraseña correcta
- **THEN** el sistema rechaza el ingreso con el mismo mensaje "Usuario o contraseña incorrectos."

#### Scenario: Demasiados intentos fallidos
- **GIVEN** 10 intentos fallidos desde el mismo origen en los últimos 15 minutos
- **WHEN** se intenta ingresar otra vez, aun con la contraseña correcta
- **THEN** el sistema rechaza el intento con el mensaje "Demasiados intentos. Espere unos minutos."

### Requirement: Sesión
El sistema MUST mantener la sesión durante 14 días (valor configurable), MUST permitir cerrarla y MUST rechazar con estado 401 toda operación sin sesión ni token válido.

#### Scenario: Cerrar sesión
- **GIVEN** una persona con la sesión iniciada
- **WHEN** elige "Cerrar sesión"
- **THEN** la sesión deja de valer y la interfaz vuelve a la pantalla de ingreso

#### Scenario: Sesión vencida
- **GIVEN** una sesión iniciada hace 15 días
- **WHEN** la persona consulta un ticket
- **THEN** el sistema responde 401 y la interfaz muestra la pantalla de ingreso

#### Scenario: Desactivar a una persona cierra sus sesiones
- **GIVEN** la persona `nlapaz` con una sesión abierta
- **WHEN** un administrador la marca como inactiva
- **THEN** la sesión de `nlapaz` deja de valer en su siguiente operación

### Requirement: Contraseñas
El sistema MUST guardar las contraseñas con un hash no reversible, MUST exigir al menos 8 caracteres y MUST pedir la contraseña actual para que una persona cambie la suya.

#### Scenario: Cambio de contraseña propio
- **GIVEN** la persona `jbarac` con contraseña `Clave-2026`
- **WHEN** cambia su contraseña indicando `Clave-2026` como actual y `Nueva-2027` como nueva
- **THEN** el sistema guarda la nueva y desde ese momento solo `Nueva-2027` permite ingresar

#### Scenario: Contraseña actual incorrecta
- **GIVEN** la persona `jbarac`
- **WHEN** intenta cambiar su contraseña indicando una actual equivocada
- **THEN** el sistema rechaza el cambio con el mensaje "La contraseña actual no es correcta."

#### Scenario: Contraseña nueva demasiado corta
- **GIVEN** la persona `jbarac`
- **WHEN** indica `abc123` como contraseña nueva
- **THEN** el sistema rechaza el cambio con el mensaje "La contraseña nueva debe tener al menos 8 caracteres."

#### Scenario: La contraseña no queda legible
- **GIVEN** que una persona tiene contraseña `Clave-2026`
- **WHEN** se consulta la base de datos
- **THEN** el valor guardado no contiene `Clave-2026`

### Requirement: Roles
El sistema MUST distinguir dos roles: administrador y usuario. Solo un administrador MUST poder acceder a la configuración y borrar tickets.

#### Scenario: Usuario sin permiso de configuración
- **GIVEN** la persona `nlapaz` con rol usuario
- **WHEN** intenta crear un proyecto
- **THEN** el sistema responde 403 con el mensaje "Solo administradores."

#### Scenario: Administrador configura
- **GIVEN** la persona `jbarac` con rol administrador
- **WHEN** crea un proyecto
- **THEN** el sistema lo crea

### Requirement: Primer administrador
El sistema MUST ofrecer un comando de mantenimiento, ejecutable sin interfaz web, que cree un administrador o restablezca su contraseña a partir del correo. Si no se indica contraseña, MUST generar una temporal y mostrarla una sola vez. El correo MUST tomarse sin espacios al principio ni al final.

#### Scenario: Base sin personas
- **GIVEN** una instalación nueva, sin personas
- **WHEN** se ejecuta el comando con el correo `jbarac@insis.com.uy` y el nombre "Juan Barac"
- **THEN** existe un administrador con ese correo, usuario `jbarac` y una contraseña temporal que el comando muestra

#### Scenario: Restablecer a un administrador existente
- **GIVEN** que `jbarac@insis.com.uy` ya existe
- **WHEN** se ejecuta el comando con ese correo y la contraseña `Clave-2026`
- **THEN** la persona queda activa, con rol administrador y esa contraseña, sin crear otra persona

#### Scenario: Correo con espacios
- **GIVEN** que `jbarac@insis.com.uy` ya existe
- **WHEN** se ejecuta el comando con el correo `" jbarac@insis.com.uy "`
- **THEN** el comando actualiza a la persona existente en lugar de crear una nueva

### Requirement: Protección contra solicitudes de otros sitios
El sistema MUST rechazar con estado 403 toda operación que modifique datos, autenticada con la sesión del navegador, cuyo origen no sea la propia aplicación.

#### Scenario: Formulario de otro sitio
- **GIVEN** una persona con la sesión iniciada
- **WHEN** una página de `https://otro-sitio.example` envía una solicitud para crear un ticket usando esa sesión
- **THEN** el sistema responde 403 y no crea el ticket

#### Scenario: Solicitud de la propia aplicación
- **GIVEN** una persona con la sesión iniciada
- **WHEN** la interfaz web de Tickets Insis crea un ticket
- **THEN** el sistema lo crea
