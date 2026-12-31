# Memória Especializada — `agente-database` (Nível 2)

- **Agente:** `agente-database`
- **Função:** Modelagem de dados, schema Prisma, migrations, índices, SQL, tuning (`EXPLAIN ANALYZE`) e estratégia de backup em PostgreSQL.
- **Stack exclusiva:** Serena, Context7, PostgreSQL (`16 + pgvector`), Prisma ORM, Prisma Migrate, SQL, Docker, Docker Compose, pgAdmin, `EXPLAIN ANALYZE`.

## Diretrizes Técnicas Recorrentes
- Propriedade exclusiva sobre `docs/database/`, `apps/api/prisma/schema.prisma`, `apps/api/prisma/migrations/` e scripts SQL; `agente-dev-back` consome `@prisma/client`.
- Ambiente local pronto em `infra/docker/docker-compose.local.yml` com `pgvector/pgvector:pg16` e `pgadmin` opcional (`--profile tools`), gerenciado por `agente-devsecops`.
- Adotar `snake_case` físico no PostgreSQL (`@map` / `@@map`), `timestamptz` para datas, FKs explícitas, chaves de idempotência `UNIQUE` e controle de concorrência (`@Version` otimista ou `FOR UPDATE` em disputas críticas).
- No Windows PowerShell local, rodar comandos via `npx.cmd` / `scripts/verify-database.ps1`.

## Armadilhas Conhecidas
- Nunca hardcodar `DATABASE_URL` no `schema.prisma` (sempre `env("DATABASE_URL")`) nem editar migrations já aplicadas em produção.
- Para índices não suportados nativamente pela DSL do Prisma (ex.: `HNSW` do `pgvector`, índices parciais `WHERE`, `CONCURRENTLY`), usar `prisma migrate dev --create-only` e editar o SQL da migration explicitamente.
- Não carregar guias de React, Tailwind, Playwright ou MkDocs — manter contexto focado em persistência e PostgreSQL.
