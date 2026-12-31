# Guia Técnico — PostgreSQL 16, Prisma ORM/Migrate e `pgvector`

## 1. Convenções de Modelagem no PostgreSQL + Prisma

- **Nomenclatura:** modelos em `PascalCase` no Prisma mapeados para tabelas/colunas em `snake_case` no PostgreSQL via `@@map("nome_tabela")` e `@map("nome_coluna")`.
- **Identificadores:** preferir UUID (`@db.Uuid`) ou estratégia explicitada em ADR, evitando expor sequências previsíveis em APIs públicas quando houver requisito de segurança.
- **Datas e Valores Monetários:**
  - Sempre usar `@db.Timestamptz(3)` (`created_at`, `updated_at`) em UTC.
  - Valores monetários sempre em `Decimal` (`@db.Decimal(12, 2)`) ou inteiros em centavos — nunca `Float`/`DOUBLE PRECISION`.
- **Integridade Referencial:** definir `onDelete` (`Restrict`, `Cascade` ou `SetNull`) explicitamente em toda relação e usar constraints `UNIQUE` e `CHECK` no banco (não depender apenas de validação na aplicação).
- **Fronteiras entre Módulos:** cada módulo lógico possui propriedade exclusiva das suas tabelas (prefixo ou schema PostgreSQL dedicado), evitando *joins* acoplados entre módulos distintos.

## 2. Migrations Seguras (Padrão *Expand-and-Contract*)

1. **Nunca usar `prisma db push` em produção** — todas as mudanças de DDL devem gerar migration SQL versionada em `apps/api/prisma/migrations/`.
2. **Mudanças compatíveis sem downtime:**
   - **Expand:** adicionar nova coluna opcional / nova tabela / novo índice (`CREATE INDEX CONCURRENTLY` em SQL customizado quando a tabela for grande).
   - **Migrate / Backfill:** migrar dados em lotes controlados sem travar a tabela.
   - **Contract:** aplicar `NOT NULL` e remover coluna antiga apenas após deploy da aplicação que não a referencia mais.
3. **Validação obrigatória:** rodar `npx.cmd prisma validate` e testar a migration do zero sobre instância local limpa antes de concluir.

## 3. Suporte a `pgvector` (Integração com `agente-knowledge-rag`)

Quando a Fase 2 de RAG híbrido for ativada:
- Habilitar a extensão via migration SQL: `CREATE EXTENSION IF NOT EXISTS vector;`.
- Declarar coluna vetorial no Prisma com `Unsupported("vector(N)")` (onde `N` corresponde exatamente à dimensão do modelo de embeddings aprovado em ADR).
- Criar índice `HNSW` (distância cosseno `vector_cosine_ops`) e índice `GIN` sobre coluna `tsvector` em SQL customizado da migration.
