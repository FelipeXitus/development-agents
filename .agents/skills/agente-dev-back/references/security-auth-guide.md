# Guia de Segurança Backend — JWT, RBAC e Hardening

## 1. Autenticação (JWT)

- Ler segredos, emissor (`issuer`), audiência (`audience`) e expiração exclusivamente via `ConfigService` com validação na inicialização (falhar rápido se `JWT_SECRET` estiver ausente ou fraco).
- Usar tempos de expiração curtos para access tokens e estratégia segura para refresh tokens (quando prevista na especificação).
- Nunca registrar tokens `Authorization`, senhas ou PII sensível em logs.

## 2. Autorização (RBAC)

- Aplicar política **deny-by-default** via guard global (`JwtAuthGuard` + decorator explícito `@Public()` apenas para rotas intencionalmente abertas como healthcheck e login).
- Implementar `RolesGuard` + decorator `@Roles(...)` verificando papéis explícitos no payload validado do usuário autenticado.
- Validar **autorização em nível de recurso (ownership/tenant)**: garantir que um usuário autenticado não acesse ou altere recursos pertencentes a outro usuário sem papel administrativo autorizado (prevenção de BOLA/IDOR).

## 3. Proteção de Dados e Superfície de Ataque

- Armazenar senhas exclusivamente com hash forte e salt (`bcrypt` ou `argon2`), nunca em texto plano.
- Configurar CORS restritivo por variável de ambiente (nunca `*` com `credentials: true` em produção).
- Utilizar cabeçalhos seguros (`helmet`) e rate limiting (`@nestjs/throttler`) nas rotas sensíveis (login, cadastro, recuperação de senha) conforme especificação.
- Retornar mensagens de erro seguras (ex.: erro genérico em falha de login para não enumerar usuários).
