# Registro Persistente de Decisões e Resultados

Log compacto e cronológico das decisões estruturais e validações consolidadas entre sessões/ondas.
**Regra:** manter entradas breves (1 linha por marco) apontando para o artefato completo.

| Data | Onda / Escopo | Decisão ou Marco Validado | Evidência / Artefato | Status |
| --- | --- | --- | --- | --- |
| 2026-12-31 | Onda 0 (Piloto) | `agente-arquiteto` migrado para `.agents/skills/` com *Progressive Disclosure* e wrapper local `structurizr.ps1` (Java 26 + Structurizr `2026.10.26`) | `.agents/skills/agente-arquiteto/SKILL.md`, `docs/architecture/diagrams/c4/workspace.dsl` | Validado |
| 2026-12-31 | Governança | Catálogo de 8 agentes, regra `governanca-multiagente.md`, protocolo de handoff e blueprint em `.agents/templates/skill-blueprint/` | `AGENTS.md`, `docs/agents/catalogo-agentes.md`, `docs/agents/protocolo-handoff.md` | Validado |
| 2026-12-31 | Onda 1 | Skills `agente-orc` e `agente-devsecops` ativadas; CI `ci-governance.yml`, `docker-compose.local.yml` (validado) e blueprint Turborepo criados | `.github/workflows/ci-governance.yml`, `infra/docker/docker-compose.local.yml`, `docs/orchestration/monorepo-blueprint.md` | Validado |
| 2026-12-31 | Otimização Pré-Onda 2 | Arquitetura de 3 níveis de memória (Global, Especializada, Tarefa), protocolo de contexto mínimo, delegação inteligente e RAG em 3 camadas implementados | `docs/agents/estrategia-contexto-memoria-rag.md`, `docs/memory/global-memory.md`, `memory-manager.ps1`, `retrieve-context.ps1` | Validado |
| 2026-12-31 | Onda 2 | Skills `agente-dev-back` (NestJS/Prisma/JWT/RBAC/OpenAPI/GraphQL) e `agente-dev-front` (React/Vite/Tailwind/shadcn/ui/Zod/RHF) ativadas com Memória Nível 2 e scripts `verify-backend.ps1` / `verify-frontend.ps1` | `.agents/skills/agente-dev-back/SKILL.md`, `.agents/skills/agente-dev-front/SKILL.md` | Validado |
| 2026-12-31 | Onda 3 | Skills `agente-qa` (Vitest/RTL/MSW/jest-dom/Jest/Playwright/Newman) e `agente-review` (Serena/Context7/ESLint/SonarQube, somente leitura) ativadas com Memória Nível 2 e scripts `run-qa-checks.ps1` / `run-review-checks.ps1` | `.agents/skills/agente-qa/SKILL.md`, `.agents/skills/agente-review/SKILL.md` | Validado |
| 2026-12-31 | Onda 4 | Skill `agente-doc` (MkDocs Material + Mermaid) ativada com Memória Nível 2, `mkdocs.yml`, `requirements-docs.txt`, `docs/index.md` e `verify-docs.ps1` — plataforma completa com 8/8 agentes ativos | `.agents/skills/agente-doc/SKILL.md`, `mkdocs.yml`, `docs/index.md` | Validado |
| 2026-12-31 | Fase A + Onda 5 | Governança expandida de 8 para 12 agentes com fronteiras de dono único (`prisma/` → `agente-database`, `packages/ui/` → `agente-ux-ui`, `requirements/` → `agente-po`, `docs/knowledge/` → `agente-knowledge-rag`) e skill `agente-po` ativada (9/12 ativos) | `AGENTS.md`, `docs/agents/catalogo-agentes.md`, `.agents/skills/agente-po/SKILL.md` | Validado |
