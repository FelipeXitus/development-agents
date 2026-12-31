# Estratégia de Otimização do Ambiente Multiagente (Contexto, Memória e RAG)

Este documento define as **7 estratégias operacionais** adotadas na plataforma `development-agents` para maximizar precisão, previsibilidade e eficiência de tokens no ambiente **Antigravity + Gemini + Serena + Context7**.

---

## 1. Contexto Mínimo

**Princípio:** enviar ao agente apenas as informações estritamente necessárias para a decisão ou execução da tarefa atual.

### Regras Práticas
- **Regras permanentes (`always_on`) curtas:** `.agents/rules/` contém apenas invariantes universais; guias extensos vivem em `references/` sob demanda (*Progressive Disclosure*).
- **Pacote mínimo por delegação:** ao delegar uma tarefa, o `agente-orc` fornece:
  1. Ponteiro para a Memória Global (Nível 1), se necessário.
  2. Somente a skill/memória especializada do agente acionado (Nível 2).
  3. A Memória de Tarefa (Nível 3) contendo **apenas** objetivo, lista exata de arquivos relevantes, dependências, critérios de aceite e resumo das decisões anteriores.
- **Proibido despejar histórico bruto:** nunca colar logs extensos, arquivos inteiros irrelevantes ou conversas antigas completas em handoffs; referenciar caminhos exatos e trechos específicos.

---

## 2. Memória Persistente

Decisões arquiteturais, resultados de validação e aprendizados operacionais são registrados de forma estruturada e versionada para sobreviver entre sessões:
- **Decisões arquiteturais:** `docs/architecture/adr/ADR-NNN-*.md`.
- **Log consolidado de decisões e entregas:** [docs/memory/decisions-log.md](../memory/decisions-log.md).
- **Memória global do projeto (Antigravity + Serena):** [docs/memory/global-memory.md](../memory/global-memory.md) e `.serena/memories/global_context.md`.

---

## 3. Especialização

Cada agente possui sua própria skill isolada em `.agents/skills/<agente>/` contendo exclusivamente:
- `SKILL.md` enxuto (responsabilidade, entregáveis, fluxo e restrições do papel).
- `references/agent-memory.md` (Memória Nível 2 exclusiva daquele papel e stack).
- `references/`, `resources/templates/` e `scripts/` específicos da sua função.

Um agente **não carrega** guias de outros especialistas (ex.: `agente-dev-back` não carrega instruções de `shadcn/ui`, `Playwright` ou `MkDocs`).

---

## 4. Execução Determinística

Tarefas repetitivas, previsíveis ou auditáveis devem ser executadas por **scripts versionados** em vez de passos manuais sujeitos a variação do modelo:
- **Arquitetura C4:** `.agents/skills/agente-arquiteto/scripts/structurizr.ps1` (`version`, `validate`, `inspect`, `export`, `all`).
- **Orquestração e links:** `.agents/skills/agente-orc/scripts/check-orchestration.ps1`.
- **Gestão dos 3 níveis de memória:** `.agents/skills/agente-knowledge-rag/scripts/memory-manager.ps1` (`create`, `archive`, `discard`, `audit`).
- **Indexação e orçamento de tokens:** `.agents/skills/agente-knowledge-rag/scripts/build-knowledge-index.ps1` e `token-budget-report.ps1`.
- **Recuperação seletiva de contexto (RAG local):** `.agents/skills/agente-knowledge-rag/scripts/retrieve-context.ps1`.
- **Segurança, ambiente e infra:** `.agents/skills/agente-devsecops/scripts/devsecops-check.ps1`.

---

## 5. Delegação Inteligente

O `agente-orc` aciona **somente os agentes estritamente necessários** para o tipo de demanda (ver matriz completa em [orchestration-playbook.md](../../.agents/skills/agente-orc/references/orchestration-playbook.md)):
- Evita pipeline completo quando a mudança é localizada (ex.: ajuste de documentação não aciona `agente-dev-back` nem `agente-qa`; correção isolada de bug sem mudança de contrato não aciona `agente-arquiteto`).
- Executa em paralelo apenas etapas independentes com contrato estabilizado (ex.: `agente-dev-back` + `agente-dev-front`, ou `agente-qa` + `agente-review`).

---

## 6. Arquitetura de Memória em 3 Níveis

| Nível | Nome | Localização | Conteúdo | Ciclo de Vida |
| --- | --- | --- | --- | --- |
| **Nível 1** | **Memória Global** | `docs/memory/global-memory.md` (espelho Serena: `.serena/memories/global_context.md`) | Stack tecnológica, padrões arquiteturais, convenções de código, regras de segurança e critérios gerais de qualidade | Persistente; atualizada apenas quando decisões estruturais/ADRs mudam |
| **Nível 2** | **Memória Especializada** | `.agents/skills/<agente>/references/agent-memory.md` | Stack, padrões técnicos, restrições, armadilhas conhecidas e checklists exclusivos de cada agente | Persistente por agente; carregada sob demanda apenas quando o agente é ativado |
| **Nível 3** | **Memória de Tarefa** | `docs/memory/tasks/active/TASK-<id>-<slug>.md` | **Exclusivamente:** Objetivo, Arquivos relevantes, Dependências, Critérios de aceite e Resumo das decisões anteriores | **Efêmera:** após conclusão, **arquivar** em `docs/memory/tasks/archive/` ou **descartar** via `memory-manager.ps1` |

> O arquivo `.serena/project.yml` ignora `_archive/.*` em `ignored_memory_patterns`, e o script `retrieve-context.ps1` exclui `docs/memory/tasks/archive/` por padrão, garantindo que tarefas encerradas não poluam o contexto ativo.

---

## 7. Estratégia de RAG (Retrieval-Augmented Generation)

Em vez de carregar grandes volumes de documentação ou código no prompt, a plataforma opera **RAG em 3 camadas complementares**:

### Camada 1 — RAG Externo de Documentação Técnica (Ativo)
- **Ferramenta:** **Context7 MCP** (`resolve-library-id` → `query-docs`).
- **Uso:** recuperar trechos atualizados de documentação oficial (NestJS, Prisma, React, Vite, Tailwind, shadcn/ui, Zod, Vitest, Playwright, Terraform, etc.) sob demanda.

### Camada 2 — RAG Estrutural de Código (Ativo / Pronto para Onda 2)
- **Ferramenta:** **Serena MCP** (navegação simbólica via LSP).
- **Uso:** localizar definições, referências e símbolos exatos no código sem ler arquivos inteiros desnecessariamente.

### Camada 3 — RAG de Conhecimento Interno do Projeto
- **Fase 1 — Recuperação Determinística Local (Ativa hoje):**
  - Script [retrieve-context.ps1](../../.agents/skills/agente-knowledge-rag/scripts/retrieve-context.ps1) realiza busca seletiva por palavras-chave e escopo sobre `requirements/`, `docs/architecture/`, `docs/agents/`, `docs/knowledge/`, `docs/memory/` (excluindo `archive/`), `docs/database/`, `docs/design/` e `docs/orchestration/`, retornando apenas os trechos mais relevantes (*top-K* com caminho, linha e economia estimada de tokens) para compor a Memória de Tarefa (Nível 3).
  - Script [build-knowledge-index.ps1](../../.agents/skills/agente-knowledge-rag/scripts/build-knowledge-index.ps1) gera `docs/knowledge/knowledge-index.json` com hash SHA-256 (cache incremental) e estimativa de tokens.
- **Fase 2 — RAG Semântico e Híbrido com `pgvector` (Infra preparada / Evolução):**
  - **Motor pronto no ambiente local:** `infra/docker/docker-compose.local.yml` já utiliza `pgvector/pgvector:pg16`, pronto para `CREATE EXTENSION IF NOT EXISTS vector;` e busca híbrida (`tsvector` + `pgvector` HNSW + RRF) coordenada entre `agente-knowledge-rag` e `agente-database`.
