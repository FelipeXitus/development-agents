# Base de Conhecimento Estruturada (`docs/knowledge/`)

Este diretório é gerenciado exclusivamente pelo **`agente-knowledge-rag`** e concentra os artefatos **agent-first** de indexação, cache, recuperação contextual (RAG) e otimização de tokens.

---

## Artefatos Gerenciados

- **[knowledge-index.json](knowledge-index.json):** índice determinístico dos documentos ativos do repositório com domínio, headings, estimativa de tokens e hash `sha256` para cache incremental (gerado via `build-knowledge-index.ps1`).
- **[token-optimization-report.md](token-optimization-report.md):** medição real de consumo de tokens por camada (`always_on`, Memória Nível 1, Skills, Memórias Nível 2 e economia do RAG seletivo — gerado via `token-budget-report.ps1`).

## Operação Local (Scripts Determinísticos)

```powershell
# 1. Atualizar índice estruturado e hashes de cache
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/build-knowledge-index.ps1"

# 2. Recuperar somente trechos relevantes (RAG local)
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/retrieve-context.ps1" -Query "<termos>" -Scope all -MaxResults 5

# 3. Auditar os 3 níveis de memória
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/memory-manager.ps1" -Action audit

# 4. Gerar/atualizar relatório real de otimização de tokens
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/token-budget-report.ps1" -WriteReport
```
