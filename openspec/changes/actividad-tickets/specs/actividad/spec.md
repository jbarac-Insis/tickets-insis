# Spec Delta

## Purpose

Registrar el trabajo hecho sobre cada ticket: comentarios, horas, adjuntos, vínculos con otros tickets y el historial de cambios.

## ADDED Requirements

### Requirement: Comentarios
El sistema MUST permitir agregar comentarios en Markdown a un ticket. Un comentario vacío MUST rechazarse. Al comentar, MUST actualizarse la fecha de modificación del ticket y quien comenta MUST quedar como seguidor. Solo el autor o un administrador MUST poder editar o borrar un comentario. Los comentarios MUST mostrarse del más antiguo al más reciente, indicando si fueron editados.

#### Scenario: Agregar un comentario
- **GIVEN** el ticket `ACT-100`
- **WHEN** Natalia comenta "Ya lo estoy mirando"
- **THEN** el comentario aparece al final, con Natalia como autora, y Natalia pasa a seguir `ACT-100`

#### Scenario: Comentario vacío
- **GIVEN** el ticket `ACT-100`
- **WHEN** alguien envía un comentario con solo espacios
- **THEN** el sistema lo rechaza con el mensaje "El comentario está vacío."

#### Scenario: Editar un comentario propio
- **GIVEN** un comentario de Natalia en `ACT-100`
- **WHEN** Natalia lo modifica
- **THEN** se guarda el texto nuevo y el comentario se marca como editado

#### Scenario: Borrar un comentario ajeno
- **GIVEN** un comentario de Natalia y la persona Nico, con rol usuario
- **WHEN** Nico intenta borrarlo
- **THEN** el sistema responde 403 con el mensaje "Solo el autor puede borrar el comentario."

### Requirement: Registro de horas
El sistema MUST permitir registrar tiempo trabajado en un ticket con duración, fecha y hora de inicio (por defecto, el momento actual) y un detalle opcional. Al registrar, el tiempo registrado del ticket MUST pasar a ser la suma de sus registros, y la estimación restante, si existe, MUST bajar en esa duración sin quedar negativa. Solo el autor o un administrador MUST poder modificar o borrar un registro; al borrarlo, el tiempo registrado se MUST recalcular.

#### Scenario: Registrar horas
- **GIVEN** el ticket `ACT-100` con estimación restante de 8 horas y sin horas registradas
- **WHEN** Horacio registra "2h 30m" el 2026-12-01 a las 09:00 con detalle "análisis"
- **THEN** el tiempo registrado es 2,5 horas y la estimación restante 5,5 horas

#### Scenario: Más horas que lo estimado
- **GIVEN** el ticket con estimación restante de 1 hora
- **WHEN** se registran 3 horas
- **THEN** la estimación restante queda en 0

#### Scenario: Duración inválida
- **GIVEN** el ticket `ACT-100`
- **WHEN** se registra "nada"
- **THEN** el sistema lo rechaza con el mensaje "Indique el tiempo trabajado (ej.: 2h 30m)."

#### Scenario: Borrar un registro
- **GIVEN** dos registros de Horacio en `ACT-100`, de 2 y 1 hora
- **WHEN** Horacio borra el de 1 hora
- **THEN** el tiempo registrado de `ACT-100` queda en 2 horas

### Requirement: Adjuntos
El sistema MUST permitir subir uno o varios archivos a un ticket, de hasta 50 MB cada uno, conservando su nombre original con acentos. Las imágenes (PNG, JPEG, GIF, WebP), los PDF y los textos planos MUST poder verse en el navegador; el resto MUST descargarse. Los adjuntos importados de Jira que no se descargaron MUST abrir su dirección original. Solo el autor o un administrador MUST poder borrar un adjunto. Cada adjunto agregado MUST quedar en el historial.

#### Scenario: Subir dos archivos
- **GIVEN** el ticket `ACT-100`
- **WHEN** Juan sube `captura-error.png` y `log facturación.txt`
- **THEN** los dos aparecen en Adjuntos con su nombre y tamaño, y el historial registra ambos

#### Scenario: Archivo demasiado grande
- **GIVEN** el ticket `ACT-100`
- **WHEN** alguien sube un archivo de 60 MB
- **THEN** el sistema lo rechaza con el mensaje "El archivo supera los 50 MB." y no guarda nada

#### Scenario: Ver una imagen
- **GIVEN** el adjunto `captura-error.png`
- **WHEN** alguien lo abre
- **THEN** el navegador muestra la imagen

#### Scenario: Descargar un archivo que no se puede mostrar
- **GIVEN** el adjunto `reporte.xlsx`
- **WHEN** alguien lo abre
- **THEN** el navegador lo descarga con el nombre `reporte.xlsx`

### Requirement: Vínculos entre tickets
El sistema MUST permitir vincular dos tickets con un tipo de vínculo y una dirección (saliente o entrante). Un ticket MUST NOT vincularse consigo mismo, y un mismo vínculo (tipo, origen y destino) MUST NOT repetirse. Al vincular, ambos tickets MUST registrar el vínculo en su historial. Un vínculo con un ticket que no existe en la aplicación (por ejemplo, de un proyecto de Jira no importado) MUST conservarse mostrando solo su clave.

#### Scenario: Vincular
- **GIVEN** los tickets `ACT-1` y `CT-1`
- **WHEN** se indica que `ACT-1` bloquea a `CT-1`
- **THEN** `ACT-1` muestra "bloquea a CT-1" y `CT-1` muestra "es bloqueado por ACT-1"

#### Scenario: Vínculo consigo mismo
- **GIVEN** el ticket `ACT-1`
- **WHEN** se intenta vincular `ACT-1` con `ACT-1`
- **THEN** el sistema lo rechaza con el mensaje "No se puede vincular un ticket consigo mismo."

#### Scenario: Vínculo repetido
- **GIVEN** que `ACT-1` ya bloquea a `CT-1`
- **WHEN** se vuelve a indicar que `ACT-1` bloquea a `CT-1`
- **THEN** el sistema no crea un segundo vínculo

#### Scenario: Ticket no importado
- **GIVEN** un vínculo importado de `CT-2439` a `TMGW702-38`, que no se importó
- **WHEN** se consulta `CT-2439`
- **THEN** el vínculo muestra la clave `TMGW702-38` con la indicación "(no importado)"

### Requirement: Historial del ticket
El sistema MUST permitir consultar el historial de un ticket con autor, fecha, campo, valor anterior y valor nuevo, del cambio más reciente al más antiguo, con un máximo de 300 entradas. Los nombres de campo MUST mostrarse en español (Estado, Responsable, Prioridad, Resumen, etc.).

#### Scenario: Historial de un ticket con cambios
- **GIVEN** el ticket `ACT-100` al que se le cambió la prioridad y después el estado
- **WHEN** se consulta su historial
- **THEN** la primera entrada es el cambio de estado y la segunda el de prioridad

#### Scenario: Ticket sin cambios
- **GIVEN** un ticket recién creado
- **WHEN** se consulta su historial
- **THEN** se muestra "Sin cambios registrados."
