# Guia de Índices, Tuning (`EXPLAIN ANALYZE`) e Backup/PITR

## 1. Estratégia de Indexação no PostgreSQL

| Tipo de Índice | Quando Usar | Atenção |
| --- | --- | --- |
| **B-Tree (simples ou composto)** | Igualdade (`=`), faixa (`<`, `>`, `BETWEEN`), ordenação (`ORDER BY`) e chaves estrangeiras frequentemente filtradas | Ordem das colunas importa: colunas de igualdade primeiro, coluna de faixa/ordenação depois |
| **Índice Parcial (`WHERE`)** | Consultas recorrentes sobre subconjunto pequeno (ex.: `WHERE status = 'PENDING'` ou `WHERE deleted_at IS NULL`) | Reduz tamanho em disco e custo de escrita |
| **GIN** | Colunas `JSONB`, arrays e busca textual (`tsvector`) | Custo maior de escrita; justificar por padrão real de consulta |
| **HNSW (`pgvector`)** | Busca por similaridade semântica em vetores de embeddings | Ajustar `m` e `ef_construction` conforme memória e recall |

> Não criar índices especulativos sem consulta real que os utilize: cada índice extra penaliza `INSERT`/`UPDATE` e aumenta espaço/vacuum.

## 2. Protocolo de Análise com `EXPLAIN (ANALYZE, BUFFERS)`

Ao investigar lentidão ou validar consultas críticas:
1. Executar `EXPLAIN (ANALYZE, BUFFERS)` sobre volume representativo (para comandos de escrita em teste local, envolver em `BEGIN; ... ROLLBACK;`).
2. Analisar obrigatoriamente:
   - **Seq Scan** em tabelas médias/grandes onde deveria haver **Index Scan** ou **Index Only Scan**.
   - **Divergência entre linhas estimadas e reais** (sinal de estatísticas desatualizadas → `ANALYZE`).
   - **Shared Hit vs. Shared Read** e *temp written* (pressão de memória / `work_mem`).
   - **Consultas N+1** geradas pelo ORM (coordenar refatoração com `agente-dev-back` para `include`/`select` controlado).
3. Registrar plano antes/depois em `docs/database/` usando `explain-analyze-report.template.md`.

## 3. Estratégia de Backup, PITR e Recuperação

- **RPO e RTO:** devem ser confirmados com negócio/arquitetura (`Em Aberto` até formalização).
- **Camadas recomendadas:**
  - **Backup lógico (`pg_dump -Fc`):** útil para migrações pontuais, snapshots antes de alterações críticas e ambientes dev/staging.
  - **Backup físico + arquivamento contínuo de WAL (PITR):** obrigatório para produção com RPO baixo (minutos).
- **Segurança e Teste:** backups criptografados em repouso/trânsito, sem credenciais em scripts, com **teste periódico de restore** documentado (backup não testado não é garantia de recuperação).
