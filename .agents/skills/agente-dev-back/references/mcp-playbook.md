# Playbook MCP — `agente-dev-back`

Seguir a política compartilhada em [mcp-base-policy.md](../../../../docs/agents/mcp-base-policy.md).

## Foco Específico de Backend
- **Serena MCP:** inspecionar módulos alvo, DTOs, guards JWT/RBAC, serviços dependentes e tipos gerados em `@prisma/client` antes de editar `apps/api/src/`.
- **Context7 MCP:** validar APIs e versões oficiais de NestJS (`@nestjs/common`, `@nestjs/swagger`, `@nestjs/graphql`, `@nestjs/jwt`, `@nestjs/passport`), Prisma Client, `class-validator` e `class-transformer`.
