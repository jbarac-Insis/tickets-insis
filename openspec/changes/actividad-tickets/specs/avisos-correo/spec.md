# Spec Delta

## Purpose

Avisar por correo a las personas involucradas en un ticket cuando hay actividad relevante, sin que un problema con el correo afecte el trabajo.

## ADDED Requirements

### Requirement: Avisos de actividad
Si hay un servidor de correo configurado, el sistema MUST enviar un aviso cuando se crea un ticket, se comenta, cambia de estado o cambia de responsable. Los destinatarios MUST ser los seguidores, el responsable y el informante, con correo y activos, salvo quien hizo la acción. El asunto MUST ser `[<CLAVE>] <resumen>` y el cuerpo MUST indicar quién hizo qué, incluir el comentario o la descripción cuando corresponda y un enlace al ticket. Otros cambios MUST NOT generar aviso.

#### Scenario: Aviso de comentario
- **GIVEN** el ticket `ACT-100`, seguido por Juan y Horacio, y un servidor de correo configurado
- **WHEN** Horacio comenta "Listo el respaldo"
- **THEN** Juan recibe un correo con asunto "[ACT-100] Durazno – error al facturar", que dice que Horacio comentó, con el texto del comentario y el enlace, y Horacio no recibe correo

#### Scenario: Cambio de estado
- **GIVEN** el mismo ticket
- **WHEN** Juan lo pasa de En Curso a Validación
- **THEN** Horacio recibe un correo que dice que Juan cambió el estado de "En Curso" a "Validación"

#### Scenario: Cambio de prioridad
- **GIVEN** el mismo ticket
- **WHEN** Juan cambia la prioridad
- **THEN** no se envía ningún correo

#### Scenario: Destinatario sin correo
- **GIVEN** que el informante es una persona importada sin correo
- **WHEN** hay un comentario
- **THEN** el aviso se envía solo a quienes tienen correo

### Requirement: El correo no afecta las operaciones
Sin servidor de correo configurado, el sistema MUST funcionar sin enviar avisos. Si el envío falla, la operación que lo originó MUST completarse igual y el error MUST quedar en el registro del servidor.

#### Scenario: Sin configuración
- **GIVEN** la aplicación sin servidor de correo configurado
- **WHEN** alguien comenta un ticket
- **THEN** el comentario se guarda y no se intenta enviar correo

#### Scenario: Servidor de correo caído
- **GIVEN** un servidor de correo configurado que no responde
- **WHEN** alguien comenta un ticket
- **THEN** el comentario se guarda, la persona no ve ningún error y el registro del servidor anota el fallo de envío
