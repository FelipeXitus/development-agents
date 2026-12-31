# Playbook MCP — `agente-database`

Seguir a política compartilhada em [mcp-base-policy.md](../../../../docs/agents/mcp-base-policy.md).

## Foco Específico de Persistência
- **Serena MCP (somente leitura em `apps/api/src/`):** localizar chamadas `prisma.<model>.*`, filtros (`where`), ordenações (`orderBy`) e consultas N+1 antes de alterar `schema.prisma` ou criar índices.
- **Context7 MCP:** validar sintaxe e recursos oficiais de PostgreSQL 16 (MVCC, índices B-Tree/GIN/parciais, `EXPLAIN`, PITR), Prisma ORM/Migrate (`postgresqlExtensions`, `Unsupported`) e `pgvector` (HNSW/IVFFlat).
