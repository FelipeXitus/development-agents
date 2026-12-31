# Changelog

Todas as mudanças notáveis da plataforma `development-agents` são documentadas neste arquivo seguindo [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e [Semantic Versioning 2.0.0](https://semver.org/lang/pt-BR/).

## [Unreleased]

### Added
- **Onda 0 (Piloto):** `agente-arquiteto` estruturado em `.agents/skills/` com *Progressive Disclosure*, templates e wrapper `structurizr.ps1` (Structurizr `2026.10.26` + Java 26).
- **Onda 1:** `agente-orc` e `agente-devsecops`, CI inicial (`.github/workflows/ci-governance.yml`), Docker Compose local (`infra/docker/docker-compose.local.yml`), `.env.example` e blueprint do monorepo Turborepo.
- **Estratégias de Otimização (Pré-Onda 2):** arquitetura formal de **3 níveis de memória**, contexto mínimo, matriz de delegação inteligente e RAG local determinístico (`memory-manager.ps1`, `retrieve-context.ps1`).
- **Onda 2:** `agente-dev-back` (NestJS/TypeScript/JWT/RBAC/OpenAPI/GraphQL) e `agente-dev-front` (React/Vite/Tailwind/Zod/RHF).
- **Onda 3:** `agente-qa` (Vitest/RTL/MSW/Jest/Playwright/Newman) e `agente-review` (Serena/Context7/ESLint/SonarQube, somente leitura).
- **Onda 4:** `agente-doc`, portal `mkdocs.yml` (MkDocs Material + Mermaid), `requirements-docs.txt` e `docs/index.md`.
- **Fase A + Ondas 5–8:** expansão da governança para 12 agentes com dono único e ativação de `agente-po`, `agente-knowledge-rag` (com `knowledge-index.json`, `token-budget-report.ps1` e Compose `pgvector` + `pgAdmin`), `agente-database` e `agente-ux-ui`.
- **Evolução — Blocos 1 e 2:** remoção de duplicidades (D1–D4), protocolo formal de comunicação (`protocolo-comunicacao.md`, `agent-message.schema.json`, `validate-messages.ps1`), enxugamento de `AGENTS.md`/`global-memory.md`, Quality Gates unificados (`QG-01..QG-08`, `scripts/run-quality-gates.ps1`, `quality-gates.yml`), Agent Eval Framework (`.agents/evals/`) e Aprendizagem Contínua Controlada com **4 Guardrails** (`validate-learning-proposal.ps1`).
- **Bloco 3 (Onda 9):** `agente-tech-health`, inventário `docs/tech-health/dependencies-inventory.json`, `docs/tech-health/eol-calendar.md` e integração ao `QG-03`.
- **Bloco 4 (Onda 10):** `agente-governance`, `CHANGELOG.md`, `docs/governance/README.md` e script `verify-governance.ps1` ativando o `QG-08`.
- **Bloco 5 (Onda 11):** `agente-performance`, `docs/performance/performance-budgets.json`, `tests/performance/` e `run-perf-checks.ps1` integrado ao `QG-08` — plataforma concluída com **15/15 agentes ativos**.
