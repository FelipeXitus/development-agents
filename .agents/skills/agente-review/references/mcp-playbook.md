# Playbook MCP — `agente-review`

Seguir a política compartilhada em [mcp-base-policy.md](../../../../docs/agents/mcp-base-policy.md) (estritamente em **somente leitura**).

## Foco Específico de Revisão
- **Serena MCP:** rastrear referências cruzadas de interfaces/DTOs alterados, detectar violações de fronteira entre workspaces (`apps/api`, `apps/web`, `packages/ui`) e identificar regressões em chamadores.
- **Context7 MCP:** confirmar comportamentos oficiais e depreciações de frameworks (NestJS, Prisma, React, Vite, Zod, ESLint, SonarQube) antes de abrir achados para evitar falsos positivos.
