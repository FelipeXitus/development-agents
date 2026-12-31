# Guia de RAG Híbrido, `pgvector`, Embeddings Locais e Cache

## 1. Arquitetura de Busca em 2 Fases (Evolutiva)

### Fase 1 — Recuperação Determinística Local + Índice JSON (Ativa Hoje)
- **Índice:** `docs/knowledge/knowledge-index.json` gerado por `scripts/build-knowledge-index.ps1` contendo caminho, domínio, headings, tags inferidas, `sha256`, linhas e estimativa de tokens.
- **Recuperação:** `scripts/retrieve-context.ps1` pontua diversidade de termos + âncora de linha e devolve apenas *top-K* trechos exatos (`arquivo#Lstart-Lend`), reduzindo drasticamente o consumo de contexto.
- **Cache incremental:** comparação pelo `sha256` registrado no índice evita reprocessar documentos inalterados.

### Fase 2 — Busca Híbrida (Lexical `tsvector` + Vetorial `pgvector`)
Quando o acervo crescer e exigir recuperação semântica além de correspondência lexical:

1. **Motor PostgreSQL + `pgvector`:**
   - Imagem local já preparada em `infra/docker/docker-compose.local.yml`: `pgvector/pgvector:pg16`.
   - Extensão habilitada via migration gerenciada pelo **`agente-database`**: `CREATE EXTENSION IF NOT EXISTS vector;`.
2. **Modelo de Chunking Semântico:**
   - Quebrar documentos Markdown por seções (`##` / `###`) preservando cabeçalho pai + caminho do arquivo + intervalo de linhas.
   - Alvo por chunk: **250–450 tokens** com overlap de ~10–15% apenas quando a seção exceder o limite.
   - Metadados obrigatórios por chunk: `source_path`, `domain` (`requirements|architecture|database|design|agents|memory|orchestration`), `doc_status`, `sha256`, `line_start`, `line_end`, `updated_at`.
3. **Embeddings Locais vs. Gemini Embeddings:**
   - **Embeddings locais (offline/privacidade):** modelos leves executados localmente (ex.: `nomic-embed-text` / `bge-m3` via Ollama ou ONNX local) — dimensão fixa definida em ADR antes de criar a coluna `vector(N)`.
   - **Alternativa cloud:** `gemini-embedding-001` / `gemini-embedding-2` (requer chave de API via variável de ambiente, nunca versionada).
4. **Fusão Híbrida (Reciprocal Rank Fusion — RRF):**
   - Combinar ranking lexical (`ts_rank_cd` sobre `to_tsvector('portuguese', content)`) + ranking vetorial (distância cosseno `<=>` com índice `HNSW` criado pelo `agente-database`).
   - Fórmula RRF: $\text{score}(d) = \frac{1}{k + r_{\text{lex}}(d)} + \frac{1}{k + r_{\text{vec}}(d)}$ com $k = 60$.
5. **Política de Cache:**
   - **Cache de ingestão:** não recalcular embedding se `(source_path, chunk_hash)` já existir.
   - **Cache de consulta (TTL curto / invalidado por commit Git):** reutilizar resultados de consultas repetidas dentro da mesma revisão `git rev-parse HEAD`.
