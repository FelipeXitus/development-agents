# AGENTS.md — Governança do Workspace Multiagente

Plataforma de engenharia assistida por agentes em **Antigravity + Gemini + MCPs (Serena, Context7) + Turborepo + GitHub Actions**. O **`agente-arquiteto`** é o piloto que define o padrão *Progressive Disclosure* + 3 níveis de memória + scripts determinísticos.

## Agentes e Escopo Exclusivo (Dono Único)

| Skill ID | Domínio | Escopo Exclusivo de Escrita | Status |
| --- | --- | --- | --- |
| `agente-po` | Produto | `requirements/` e GitHub Issues/Projects | **Ativo** |
| `agente-arquiteto` | Arquitetura *(Piloto)* | `docs/architecture/` (`c4/workspace.dsl`, ADRs, Specs) | **Ativo** |
| `agente-orc` | Orquestração | `docs/orchestration/` e coordenação raiz Turborepo | **Ativo** |
| `agente-knowledge-rag` | Memória & RAG | `docs/knowledge/`, `docs/memory/`, `.serena/memories/` | **Ativo** |
| `agente-database` | Banco de Dados | `docs/database/`, `apps/api/prisma/` (schema, migrations, SQL) | **Ativo** |
| `agente-ux-ui` | UX/UI & Design System | `docs/design/`, `packages/ui/` (tokens, Radix/`shadcn/ui`, Storybook) | **Ativo** |
| `agente-dev-back` | Backend | `apps/api/src/` (consome `@prisma/client`) | **Ativo** |
| `agente-dev-front` | Frontend | `apps/web/src/` (consome `packages/ui/` e `packages/contracts/`) | **Ativo** |
| `agente-qa` | Qualidade & Testes | Suítes de teste (`*.spec.*`, `tests/`) e `docs/qa/` | **Ativo** |
| `agente-review` | Revisão de Código | `docs/review/` (somente leitura em código) | **Ativo** |
| `agente-doc` | Documentação | `mkdocs.yml`, `docs/index.md`, `docs/functional/` | **Ativo** |
| `agente-devsecops` | DevSecOps & Infra | `infra/`, `Dockerfile*`, `.github/workflows/`, `docs/security/` | **Ativo** |
| `agente-tech-health` | Saúde Tecnológica & CVEs | `docs/tech-health/` (somente leitura em código/pipelines) | **Ativo** |
| `agente-governance` | Governança & Releases | `docs/governance/`, `CHANGELOG.md`, `.changeset/` (somente leitura em código) | **Ativo** |
| `agente-performance` | Performance & Carga | `docs/performance/`, `tests/performance/` (somente leitura em código/DDL/infra) | **Ativo** |

> Detalhes de stack, fluxo e roadmap (incluindo expansão para 15 agentes): [docs/agents/catalogo-agentes.md](docs/agents/catalogo-agentes.md).

## Referências Centrais

- **Comunicação e Handoff:** [protocolo-comunicacao.md](docs/agents/protocolo-comunicacao.md) · [protocolo-handoff.md](docs/agents/protocolo-handoff.md)
- **Memória 3 Níveis, Contexto Mínimo e RAG:** [estrategia-contexto-memoria-rag.md](docs/agents/estrategia-contexto-memoria-rag.md)
- **Política Base de MCPs:** [mcp-base-policy.md](docs/agents/mcp-base-policy.md)
- **Customizações:** `.agents/rules/` (`always_on`), `.agents/skills/` (ativas), `.agents/templates/` e `.agents/schemas/`.

## Regras Permanentes Inegociáveis

1. **Dono único:** `agente-po`, `agente-arquiteto`, `agente-knowledge-rag`, `agente-review`, `agente-doc`, `agente-tech-health`, `agente-governance` e `agente-performance` não alteram código de produção (`apps/`).
2. **Sem invenção:** marcar qualquer lacuna ou suposição como `Premissa` ou `Em Aberto`.
3. **Validação real:** nunca declarar validação sem execução real (`Validado`, `Falhou`, `Pendente`, `Não aplicável`).
4. **Comunicação formal:** mensagens/handoffs seguem `protocolo-comunicacao.md` e `agent-message.schema.json`.
5. **Memória 3 níveis:** Nível 1 (`docs/memory/global-memory.md`), Nível 2 (`.agents/skills/<agente>/references/agent-memory.md`) e Nível 3 (`docs/memory/tasks/active/`, arquivada ou descartada após conclusão).
6. **Segurança:** zero credenciais, tokens ou segredos versionados no repositório.
