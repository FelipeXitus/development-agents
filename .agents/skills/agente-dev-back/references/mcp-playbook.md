# Playbook MCP — `agente-dev-back` (Serena e Context7)

## 1. Serena MCP (Navegação Simbólica)

- **Antes de editar:** verificar a estrutura do módulo alvo, interfaces existentes, DTOs compartilhados e serviços dependentes via busca simbólica, evitando ler arquivos inteiros fora do escopo da tarefa.
- **Em cenário pré-código (`apps/api` ausente):** registrar imediatamente que o workspace backend ainda não foi inicializado e seguir o blueprint de `docs/orchestration/monorepo-blueprint.md` (mediante autorização/handoff do `agente-orc`).

## 2. Context7 MCP (Documentação Oficial)

Consultar (`resolve-library-id` → `query-docs`) apenas quando houver dúvida real de API, versão ou breaking change em:
- **NestJS** (`@nestjs/common`, `@nestjs/swagger`, `@nestjs/graphql`, `@nestjs/jwt`, `@nestjs/passport`)
- **Prisma** (Prisma Client, migrations, transactions, PostgreSQL adapter)
- **`class-validator` / `class-transformer`**

Registrar na entrega qualquer comportamento de versão validado que tenha influenciado a implementação.
