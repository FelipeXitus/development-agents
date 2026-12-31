# Persistência e Banco de Dados (`docs/database/`)

Este diretório é gerenciado exclusivamente pelo **`agente-database`** e concentra modelos de dados (DER em Mermaid), dicionários de dados, relatórios de tuning (`EXPLAIN ANALYZE`) e estratégias de backup/recuperação.

---

## Fronteira de Responsabilidade (Dono Único)

- **`agente-database`:** dono de `docs/database/`, `apps/api/prisma/schema.prisma`, `apps/api/prisma/migrations/` e scripts SQL.
- **`agente-dev-back`:** consome o `@prisma/client` gerado; solicita novas tabelas/colunas/índices via handoff.
- **`agente-knowledge-rag`:** define requisitos de chunking/embeddings; `agente-database` implementa DDL da extensão `pgvector` e índices `HNSW`/`tsvector`.
- **`agente-devsecops`:** gerencia `infra/docker/docker-compose.local.yml`, `infra/terraform/` e segredos.

## Ambiente Local (PostgreSQL 16 + `pgvector` + `pgAdmin`)

```powershell
# Subir PostgreSQL 16 com suporte nativo a pgvector
docker compose --env-file .env -f infra/docker/docker-compose.local.yml up -d

# Subir PostgreSQL + pgAdmin (perfil opcional tools, porta 127.0.0.1:5050)
docker compose --env-file .env --profile tools -f infra/docker/docker-compose.local.yml up -d

# Auditar ambiente, schema Prisma, docs e scripts SQL
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-database/scripts/verify-database.ps1" -Action all
```
