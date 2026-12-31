# Memória Especializada — `agente-dev-back` (Nível 2)

- **Agente:** `agente-dev-back`
- **Função:** Implementação de funcionalidades backend e testes unitários iniciais.
- **Stack exclusiva:** Serena, Context7, Node.js (`v24+`), NestJS, TypeScript (`strict`), Prisma, PostgreSQL, JWT, RBAC, ESLint, Prettier, REST + OpenAPI/Swagger, GraphQL, `class-validator`, `class-transformer`, Jest/Vitest (testes unitários).

## Diretrizes Técnicas Recorrentes
- Organizar `apps/api/src/` por domínio funcional (*feature modules*: `modules/<dominio>/{controllers|resolvers,dto,services,entities,__tests__}`).
- Validar 100% das entradas externas com `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true })`.
- Nunca retornar entidades Prisma brutas diretamente em controllers/resolvers (usar DTOs de resposta explícitos para evitar vazamento de `passwordHash` ou campos internos).
- Em Windows PowerShell local, invocar `npm.cmd` / `npx.cmd` via `scripts/verify-backend.ps1` para evitar bloqueio de ExecutionPolicy do `npm.ps1`.
- Sempre sincronizar novas variáveis de ambiente em `.env.example` (somente placeholders seguros, nunca valores reais).

## Armadilhas Conhecidas
- Não criar chamadas HTTP externas ou operações lentas dentro de `$transaction` do Prisma (risco de exaustão de conexões no PostgreSQL).
- **Propriedade de banco:** `apps/api/prisma/schema.prisma`, `migrations/` e SQL pertencem exclusivamente ao `agente-database`; `agente-dev-back` consome `@prisma/client` gerado e solicita evoluções de schema via `agente-orc`.
- Não carregar guias de React/Tailwind/shadcn/ui/Playwright/MkDocs — manter contexto restrito ao domínio backend.
