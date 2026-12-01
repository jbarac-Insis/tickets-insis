# Spec Delta

## ADDED Requirements

### Requirement: Tokens en Mi perfil
Mi perfil MUST incluir una sección "Tokens de acceso" con la lista de tokens (nombre, creado, último uso, vence), el botón "Crear token" y la acción "Revocar". Al crear, MUST mostrar el valor una sola vez con el botón "Copiar" y la advertencia de que no se volverá a mostrar.

#### Scenario: Crear y copiar
- **GIVEN** Mi perfil
- **WHEN** la persona crea el token "Claude Code" y elige "Copiar"
- **THEN** el valor queda en el portapapeles y ve el aviso "Token copiado."

#### Scenario: Nombre repetido
- **GIVEN** un token "Claude Code" existente
- **WHEN** la persona crea otro con el mismo nombre
- **THEN** ve el mensaje "Ya tiene un token con ese nombre."

### Requirement: Instrucciones de conexión
Mi perfil MUST incluir una sección "Conectar con Claude" con la dirección del conector (`<base>/mcp`), el comando `claude mcp add` listo para copiar con el token recién creado o un marcador, los pasos para agregar el conector personalizado en Claude, y la lista de aplicaciones conectadas por OAuth con la acción "Desconectar".

#### Scenario: Comando listo para copiar
- **GIVEN** un token recién creado
- **WHEN** la persona mira la sección Conectar con Claude
- **THEN** ve el comando `claude mcp add --transport http tickets-insis <base>/mcp --header "Authorization: Bearer <token>"` con el token completo

#### Scenario: Sin aplicaciones conectadas
- **GIVEN** una persona que no conectó Claude por OAuth
- **WHEN** mira la lista de aplicaciones conectadas
- **THEN** ve "No hay aplicaciones conectadas."
