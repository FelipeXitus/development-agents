# Playbook MCP — `agente-database` (Serena e Context7)

## 1. Serena MCP (Análise de Padrões de Acesso a Dados)

- Antes de propor novos índices ou alterar `schema.prisma`, usar o Serena em modo somente leitura sobre `apps/api/src/` para:
  - Localizar todas as chamadas `prisma.<model>.*` afetadas por uma alteração de coluna/tabela.
  - Detectar filtros (`where`), ordenações (`orderBy`), paginações e possíveis consultas N+1.
  - Garantir que mudanças de schema não quebrem serviços ou DTOs existentes sem handoff coordenado ao `agente-dev-back`.

## 2. Context7 MCP (Documentação Oficial)

Consultar (`resolve-library-id` → `query-docs`) quando houver dúvida de versão ou recurso específico em:
- **PostgreSQL** (MVCC, locking, índices B-Tree/GIN/parciais, `EXPLAIN`, particionamento, `pg_dump`/PITR)
- **Prisma ORM / Prisma Migrate** (schema syntax, `postgresqlExtensions`, `Unsupported`, transações interativas, adapters)
- **`pgvector`** (operadores de distância, índices HNSW/IVFFlat)
