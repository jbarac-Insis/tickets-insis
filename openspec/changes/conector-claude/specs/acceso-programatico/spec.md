# Spec Delta

## Purpose

Permitir que Claude, Claude Code y scripts accedan a Tickets Insis a nombre de una persona, de forma segura y revocable.

## ADDED Requirements

### Requirement: Tokens personales
Cada persona MUST poder crear tokens personales con un nombre y vencimiento opcional, verlos listados (nombre, creación, último uso, vencimiento) y revocarlos. El valor del token MUST mostrarse una sola vez, al crearlo, y MUST guardarse solo como hash. Un administrador MUST poder revocar los tokens de cualquier persona.

#### Scenario: Crear un token
- **GIVEN** Juan en Mi perfil
- **WHEN** crea el token "Claude Code notebook"
- **THEN** ve su valor una única vez y luego la lista muestra solo nombre y fechas

#### Scenario: Token revocado
- **GIVEN** un token revocado
- **WHEN** un script lo usa
- **THEN** el sistema responde 401

### Requirement: Autenticación con token
La API y el servidor MCP MUST aceptar el token en el encabezado `Authorization: Bearer <token>`. La API MUST aceptar además `Authorization: Basic` con el correo de la persona como usuario y el token como contraseña, como en Jira Cloud. Toda acción hecha con un token MUST quedar a nombre de su dueño y MUST actualizar su fecha de último uso.

#### Scenario: Basic como en Jira Cloud
- **GIVEN** el token de Juan
- **WHEN** un script llama `GET /rest/api/3/myself` con Basic `jbarac@insis.com.uy:<token>`
- **THEN** recibe los datos de Juan

#### Scenario: Persona inactiva
- **GIVEN** un token válido de una persona desactivada
- **WHEN** se usa
- **THEN** el sistema responde 401

### Requirement: Metadatos OAuth
El sistema MUST publicar `/.well-known/oauth-protected-resource` (RFC 9728) y `/.well-known/oauth-authorization-server` (RFC 8414), con la dirección base configurada, los endpoints de autorización, token, registro y revocación, el método PKCE `S256` y los tipos de concesión `authorization_code` y `refresh_token`.

#### Scenario: Descubrimiento
- **GIVEN** la dirección base `http://10.10.10.92:8081`
- **WHEN** un cliente pide `/.well-known/oauth-authorization-server`
- **THEN** recibe `authorization_endpoint` igual a `http://10.10.10.92:8081/oauth/authorize` y `code_challenge_methods_supported` con `S256`

#### Scenario: Dirección base sin configurar
- **GIVEN** la aplicación sin dirección base configurada
- **WHEN** arranca
- **THEN** usa `http://localhost:8081` y lo advierte en el registro del servidor

### Requirement: Registro dinámico de clientes
El sistema MUST permitir que un cliente se registre (RFC 7591) indicando nombre y direcciones de retorno, y MUST devolver un `client_id`. Las direcciones de retorno MUST ser `https`, o `http` solo hacia `localhost` o `127.0.0.1`.

#### Scenario: Registro de Claude
- **GIVEN** el endpoint de registro
- **WHEN** Claude se registra con la dirección de retorno `https://claude.ai/api/mcp/auth_callback`
- **THEN** recibe un `client_id`

#### Scenario: Dirección de retorno insegura
- **GIVEN** el endpoint de registro
- **WHEN** un cliente se registra con `http://ejemplo.com/cb`
- **THEN** el sistema responde 400 con `invalid_redirect_uri`

### Requirement: Autorización con PKCE
La autorización MUST exigir PKCE `S256`, pedir el ingreso si no hay sesión y mostrar una pantalla de consentimiento con el nombre del cliente. El código de autorización MUST durar 5 minutos y usarse una sola vez. El token de acceso MUST durar 1 hora y el de renovación 90 días; al renovar, el de renovación MUST rotar y el anterior quedar inválido.

#### Scenario: Flujo completo
- **GIVEN** un cliente registrado y Juan con sesión iniciada
- **WHEN** el cliente pide autorización con PKCE, Juan acepta y el cliente canjea el código con el `code_verifier`
- **THEN** el cliente recibe un token de acceso de 1 hora y uno de renovación

#### Scenario: Verificador incorrecto
- **GIVEN** un código de autorización válido
- **WHEN** el cliente lo canjea con un `code_verifier` que no corresponde
- **THEN** el sistema responde 400 con `invalid_grant`

#### Scenario: Reuso del token de renovación
- **GIVEN** un token de renovación ya usado
- **WHEN** el cliente lo vuelve a usar
- **THEN** el sistema responde 400 con `invalid_grant`

### Requirement: Revocación OAuth
El sistema MUST ofrecer un endpoint de revocación (RFC 7009) y, en Mi perfil, la lista de aplicaciones conectadas con la opción de desconectarlas, lo que invalida sus tokens.

#### Scenario: Desconectar Claude
- **GIVEN** Claude conectado a nombre de Juan
- **WHEN** Juan elige "Desconectar" en Mi perfil
- **THEN** la siguiente llamada de Claude recibe 401

#### Scenario: Revocar un token desconocido
- **GIVEN** el endpoint de revocación
- **WHEN** un cliente pide revocar un token que no existe
- **THEN** el sistema responde 200 sin revelar si el token existía
