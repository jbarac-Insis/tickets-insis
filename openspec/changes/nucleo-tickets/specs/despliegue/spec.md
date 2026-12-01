# Spec Delta

## Purpose

Que Tickets Insis se pueda instalar y operar en un servidor Linux con PostgreSQL (y también en Windows), sin Docker, desde el primer cambio.

## ADDED Requirements

### Requirement: Artefacto único
La construcción MUST producir un único archivo ejecutable con Java 21 que incluya el backend y la interfaz web ya compilada. Al ejecutarlo, la interfaz y la API MUST servirse en el mismo puerto (por defecto 8081, configurable), sin necesitar Node.js ni un servidor web aparte. El mismo archivo MUST ejecutar los comandos de administración (por ejemplo, crear el primer administrador).

#### Scenario: Ejecutar en un servidor Linux
- **GIVEN** un servidor Linux con Java 21, una base PostgreSQL 16 accesible y la configuración completa
- **WHEN** se ejecuta el archivo de la aplicación
- **THEN** `http://<servidor>:8081/` muestra la pantalla de ingreso y la API responde en el mismo puerto

#### Scenario: Puerto ocupado
- **GIVEN** otro proceso usando el puerto configurado
- **WHEN** se ejecuta la aplicación
- **THEN** termina con un mensaje que indica que el puerto está en uso y cómo configurar otro

### Requirement: Configuración externa
Todo lo que depende del entorno (conexión a la base, usuario y contraseña, puerto, dirección base pública, carpeta de adjuntos, carpeta de registros, servidor de correo) MUST tomarse de variables de entorno o de un archivo de configuración ubicado fuera del artefacto. El artefacto MUST NOT contener contraseñas ni datos de un entorno concreto.

#### Scenario: Configuración por archivo externo
- **GIVEN** el archivo `/etc/tickets-insis/application.properties` con la conexión a la base y el puerto 8095
- **WHEN** se inicia la aplicación indicando ese archivo
- **THEN** usa esa base y atiende en el puerto 8095

#### Scenario: Falta la conexión a la base
- **GIVEN** un entorno sin la contraseña de la base configurada
- **WHEN** se inicia la aplicación
- **THEN** termina con un mensaje que nombra el dato faltante, sin mostrar otros valores de configuración

### Requirement: Portabilidad entre sistemas
La aplicación MUST funcionar igual en Linux y en Windows con PostgreSQL 16. Las rutas de archivos MUST construirse sin separadores ni unidades propios de un sistema, y los nombres de adjuntos con acentos o espacios MUST guardarse y descargarse correctamente en ambos.

#### Scenario: Adjuntos en Linux
- **GIVEN** la carpeta de adjuntos `/var/lib/tickets-insis/adjuntos` en un servidor Linux
- **WHEN** se sube y luego se descarga `log facturación.txt`
- **THEN** el archivo descargado tiene el mismo nombre y contenido

#### Scenario: Carpeta sin permisos
- **GIVEN** una carpeta de adjuntos en la que el usuario del servicio no puede escribir
- **WHEN** se inicia la aplicación
- **THEN** el registro del servidor advierte que la carpeta no tiene permiso de escritura y la verificación de estado lo informa

### Requirement: Esquema de base versionado
Al iniciar, la aplicación MUST aplicar las migraciones de esquema pendientes, en orden y una sola vez cada una. Con una base vacía MUST crear el esquema y los datos iniciales. Una migración MUST NOT borrar datos existentes salvo que el cambio lo indique expresamente. Si una migración falla, la aplicación MUST NOT quedar atendiendo con el esquema a medias.

#### Scenario: Actualizar de versión
- **GIVEN** una instalación con la versión del cambio `nucleo-tickets` y tickets cargados
- **WHEN** se reemplaza el artefacto por la versión de `actividad-tickets` y se reinicia
- **THEN** se aplican solo las migraciones nuevas y los tickets existentes se conservan

#### Scenario: Migración fallida
- **GIVEN** una migración que falla por falta de permisos del usuario de la base
- **WHEN** se inicia la aplicación
- **THEN** la aplicación termina con un mensaje que nombra la migración y el motivo, y la base queda como estaba antes de esa migración

### Requirement: Servicio en Linux
El paquete de instalación MUST incluir una unidad de servicio systemd de ejemplo que ejecute la aplicación con un usuario dedicado sin privilegios, la inicie al arrancar el servidor y la reinicie si se detiene por un error.

#### Scenario: Reinicio del servidor
- **GIVEN** la aplicación instalada como servicio y habilitada
- **WHEN** se reinicia el servidor
- **THEN** la aplicación vuelve a atender sin intervención manual

#### Scenario: Caída del proceso
- **GIVEN** la aplicación ejecutándose como servicio
- **WHEN** el proceso termina por un error
- **THEN** el servicio lo vuelve a iniciar en menos de 30 segundos

### Requirement: Registros y verificación de estado
La aplicación MUST escribir sus registros en una carpeta configurable, con rotación diaria y conservación de 30 días. MUST ofrecer una verificación de estado sin autenticación que responda 200 si la base está accesible y 503 si no, sin revelar detalles internos.

#### Scenario: Estado correcto
- **GIVEN** la aplicación con la base accesible
- **WHEN** se consulta la verificación de estado
- **THEN** responde 200

#### Scenario: Base caída
- **GIVEN** la aplicación con PostgreSQL detenido
- **WHEN** se consulta la verificación de estado
- **THEN** responde 503 sin mostrar la dirección, el usuario ni el error de la base

### Requirement: Detrás de un proxy inverso
La aplicación MUST funcionar detrás de un proxy inverso con HTTPS (por ejemplo, nginx o Apache), respetando los encabezados `X-Forwarded-Proto`, `X-Forwarded-Host` y `X-Forwarded-For`. Los enlaces que genera (correos, OAuth, conector) MUST usar la dirección base pública configurada.

#### Scenario: Publicada con HTTPS
- **GIVEN** la dirección base `https://tickets.insis.com.uy` y nginx que reenvía a `http://127.0.0.1:8081`
- **WHEN** una persona ingresa por `https://tickets.insis.com.uy`
- **THEN** la sesión funciona y la cookie de sesión se marca como segura

#### Scenario: Dirección base sin configurar detrás del proxy
- **GIVEN** la aplicación detrás del proxy sin dirección base configurada
- **WHEN** se inicia
- **THEN** el registro del servidor advierte que los enlaces generados usarán `http://localhost:8081`

### Requirement: Guía de instalación
El proyecto MUST incluir una guía de instalación en `docs/instalacion/` que cubra Linux (Java 21, creación de la base y el usuario en PostgreSQL 16, carpetas y permisos, configuración, servicio systemd, proxy inverso, respaldo con `pg_dump` y actualización de versión) y Windows.

#### Scenario: Instalación desde cero
- **GIVEN** un servidor Ubuntu Server 24.04 recién instalado y la guía
- **WHEN** una persona de soporte sigue los pasos de la guía
- **THEN** la aplicación queda atendiendo como servicio y se puede crear el primer administrador

#### Scenario: Paso que falla
- **GIVEN** la guía de instalación
- **WHEN** la conexión a PostgreSQL es rechazada durante la instalación
- **THEN** la guía tiene una sección de problemas frecuentes que indica cómo revisar `pg_hba.conf` y el usuario de la base
