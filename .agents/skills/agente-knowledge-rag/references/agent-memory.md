# Memória Especializada — `agente-knowledge-rag` (Nível 2)

- **Agente:** `agente-knowledge-rag`
- **Função:** Memória persistente (3 níveis), base de conhecimento estruturada, indexação, RAG híbrido (`pgvector`/embeddings locais), cache e otimização de tokens.
- **Stack exclusiva:** Gemini, Antigravity, MCP (Serena/Context7), PostgreSQL + `pgvector`, RAG, Embeddings locais, Markdown, Git, JSON.

## Diretrizes Técnicas Recorrentes
- Propriedade exclusiva sobre `docs/knowledge/`, `docs/memory/`, `.serena/memories/` e scripts `memory-manager.ps1`, `retrieve-context.ps1`, `build-knowledge-index.ps1` e `token-budget-report.ps1`.
- Sempre excluir `docs/memory/tasks/archive/` e `docs/architecture/diagrams/exports/` das buscas ativas por padrão para evitar ruído e gasto desnecessário de tokens.
- Utilizar hash SHA-256 por documento em `docs/knowledge/knowledge-index.json` como chave de cache incremental (re-indexar/re-embedar apenas arquivos modificados).
- Manter orçamentos-alvo: `always_on` (`AGENTS.md` + `.agents/rules/`) enxuto, Nível 1 <= 160 linhas, Nível 2 <= 40 linhas por agente, Nível 3 efêmera <= 60 linhas.

## Armadilhas Conhecidas
- Nunca editar ADRs (`docs/architecture/adr/`), `workspace.dsl` ou código de produção (`apps/`) — apenas indexar, sumarizar e referenciar.
- Coordenar alterações físicas de tabelas/índices `pgvector` com o `agente-database` e alterações de Docker/Compose com o `agente-devsecops`.
- Não declarar busca vetorial `pgvector` como ativa em produção sem banco provisionado, extensão `vector` validada e pipeline de embeddings executado de verdade.
