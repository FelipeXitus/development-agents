# Catálogo da Plataforma Multiagente (15 Agentes)

Este documento centraliza o desenho dos **15 agentes especializados** do repositório `development-agents`, tomando o **`agente-arquiteto`** como piloto estrutural e definindo fronteiras exclusivas sem sobreposição de competências.

---

## 1. Visão Geral do Ecossistema

| # | Skill ID | Nome | Status | Escopo de Escrita Exclusivo |
| --- | --- | --- | --- | --- |
| 1 | `agente-po` | Agente Product Owner | **Ativo** | `requirements/` (PRD, histórias, backlog, regras de negócio) e GitHub Issues/Projects |
| 2 | `agente-arquiteto` | Agente Arquiteto | **Ativo (Piloto)** | `docs/architecture/` |
| 3 | `agente-orc` | Agente Orquestrador | **Ativo** | `docs/orchestration/`, coordenação raiz do monorepo |
| 4 | `agente-knowledge-rag` | Agente Knowledge & RAG | **Ativo** | `docs/knowledge/`, `docs/memory/`, `.serena/memories/`, scripts de memória/RAG |
| 5 | `agente-database` | Agente Database | **Ativo** | `docs/database/`, `apps/api/prisma/` (`schema.prisma`, `migrations/`, SQL) |
| 6 | `agente-ux-ui` | Agente UX/UI | **Ativo** | `docs/design/`, `packages/ui/` (Design System, tokens, Storybook) |
| 7 | `agente-dev-back` | Agente Desenvolvedor Backend | **Ativo** | `apps/api/src/` (consome `@prisma/client`) e `packages/contracts/` (coordenado) |
| 8 | `agente-dev-front` | Agente Desenvolvedor Frontend | **Ativo** | `apps/web/src/` (consome `packages/ui/` e `packages/contracts/`) |
| 9 | `agente-qa` | Agente QA | **Ativo** | Suítes de teste (unit/componente/API/E2E) e `docs/qa/` |
| 10 | `agente-review` | Agente Revisor | **Ativo** | `docs/review/` (somente leitura em código) |
| 11 | `agente-doc` | Agente Documentador | **Ativo** | `mkdocs.yml`, `docs/index.md`, `docs/functional/` e guias publicados |
| 12 | `agente-devsecops` | Agente DevSecOps | **Ativo** | `infra/`, `Dockerfile*`, `docker-compose*`, `.github/workflows/`, `docs/security/` |
| 13 | `agente-tech-health` | Agente de Evolução Tecnológica e Vulnerabilidades | **Ativo** | `docs/tech-health/` (somente leitura em código/pipelines; recomendações `ADVISORY` ao `agente-po`) |
| 14 | `agente-governance` | Agente de Governança de Software | **Ativo** | `docs/governance/`, `CHANGELOG.md`, `.changeset/` (somente leitura em código de negócio) |
| 15 | `agente-performance` | Agente de Performance | **Ativo** | `docs/performance/`, `tests/performance/` (somente leitura em `apps/`, `packages/`, `prisma/` e `infra/`) |

---

## 2. Fluxo de Colaboração Entre Agentes

```mermaid
flowchart LR
    BIZ["Demanda de Negócio"] --> PO["agente-po<br/>PRD, US, Backlog, Regras"]
    PO --> ORC["agente-orc<br/>Plano, Delegação, Gates"]

    KRAG["agente-knowledge-rag<br/>Memória 3 Níveis, RAG, Tokens"] -. "Contexto Mínimo" .-> ORC

    ORC --> ARQ["agente-arquiteto (Piloto)<br/>Spec Técnica, C4, ADRs"]
    ORC --> UX["agente-ux-ui<br/>Wireframes, Design System, packages/ui"]
    ARQ --> DB["agente-database<br/>DER, Prisma Schema, Migrations"]

    ARQ --> ORC
    UX --> ORC
    DB --> ORC

    ORC --> BACK["agente-dev-back<br/>NestJS, API, RBAC"]
    ORC --> FRONT["agente-dev-front<br/>React/Vite, Zod/RHF"]
    ORC --> SEC["agente-devsecops<br/>Docker, CI/CD, Terraform, Sec"]

    BACK --> QA["agente-qa"]
    FRONT --> QA
    BACK --> REV["agente-review"]
    FRONT --> REV
    DB --> REV
    UX --> REV

    QA --> DOC["agente-doc<br/>MkDocs Material"]
    REV --> DOC
    DOC --> KRAG
```

---

## 3. Ficha Técnica dos Agentes

### 3.1 `agente-po` — Agente Product Owner *(Ativo)*
- **Responsabilidade:** transformar necessidades de negócio em requisitos funcionais e não funcionais, definir histórias de usuário, critérios de aceite, regras de negócio, prioridades de negócio e dependências funcionais.
- **Entregáveis:** PRD, histórias de usuário, backlog priorizado, critérios de aceite, regras de negócio e especificações funcionais pré-implementação.
- **Stack:** Gemini, Antigravity, GitHub Issues, GitHub Projects, Markdown, Mermaid, JSON, YAML.
- **Skill ativa:** [.agents/skills/agente-po/SKILL.md](../../.agents/skills/agente-po/SKILL.md)
- **Fronteira clara:** define *o quê* e *por quê* em `requirements/`; não prescreve arquitetura interna nem edita código de produção; a documentação funcional pós-entrega pertence ao `agente-doc`.

---

### 3.2 `agente-arquiteto` — Agente Arquiteto *(Ativo — Piloto)*
- **Responsabilidade:** interpretar requisitos formalizados pelo `agente-po`, definir a arquitetura macro e produzir especificação técnica, diagramas C4/Mermaid e ADRs.
- **Entregáveis:** Especificação técnica, diagramas (Structurizr DSL C1/C2/C3 + Mermaid comportamental) e ADRs.
- **Stack:** Antigravity, Gemini, Serena, Context7, Mermaid, Structurizr DSL.
- **Skill ativa:** [.agents/skills/agente-arquiteto/SKILL.md](../../.agents/skills/agente-arquiteto/SKILL.md)
- **Fronteira clara:** define decisões macro de persistência em ADR e delega modelagem física/Prisma ao `agente-database`.

---

### 3.3 `agente-orc` — Agente Orquestrador *(Ativo)*
- **Responsabilidade:** coordenar o trabalho de todos os demais agentes (planejamento técnico, delegação inteligente, paralelismo seguro, validação de gates e rastreabilidade ponta a ponta).
- **Entregáveis:** planos de execução, delegação via handoffs, coordenação, validação consolidada e matriz de rastreabilidade.
- **Stack:** GitHub Actions, Turborepo, MCP.
- **Skill ativa:** [.agents/skills/agente-orc/SKILL.md](../../.agents/skills/agente-orc/SKILL.md)
- **Fronteira clara:** converte prioridades de negócio (`agente-po`) em execução técnica; consome o contexto mínimo e a memória gerenciados pelo `agente-knowledge-rag`.

---

### 3.4 `agente-knowledge-rag` — Agente Knowledge & RAG *(Ativo)*
- **Responsabilidade:** gerenciar a memória técnica compartilhada (3 níveis), organizar e recuperar conhecimento, indexar/preservar decisões arquiteturais (somente leitura em ADRs) e otimizar o consumo de tokens dos agentes.
- **Entregáveis:** base de conhecimento estruturada (`docs/knowledge/`), memória persistente (`docs/memory/`, `.serena/memories/`), índices de documentação (`knowledge-index.json`), busca semântica e híbrida (`pgvector` + embeddings locais), cache e relatórios de otimização de tokens.
- **Stack:** Gemini, Antigravity, MCP, PostgreSQL, `pgvector`, RAG, Embeddings locais, Markdown, Git, JSON.
- **Skill ativa:** [.agents/skills/agente-knowledge-rag/SKILL.md](../../.agents/skills/agente-knowledge-rag/SKILL.md)
- **Fronteira clara:** conhecimento *agent-first* (diferente do portal humano MkDocs do `agente-doc`); somente leitura em ADRs e código de produção.

---

### 3.5 `agente-database` — Agente Database *(Ativo)*
- **Responsabilidade:** projetar, implementar e otimizar a arquitetura de persistência de dados, garantindo integridade, consistência, segurança, desempenho e escalabilidade.
- **Entregáveis:** modelos de dados, `apps/api/prisma/schema.prisma`, migrations, DER (Mermaid), índices, scripts SQL, relatórios `EXPLAIN ANALYZE`, estratégias de backup e documentação em `docs/database/`.
- **Stack:** Serena, Context7, PostgreSQL, Prisma ORM, Prisma Migrate, SQL, Docker, Docker Compose, pgAdmin, `EXPLAIN ANALYZE`.
- **Skill ativa:** [.agents/skills/agente-database/SKILL.md](../../.agents/skills/agente-database/SKILL.md)
- **Fronteira clara:** dono único de `schema.prisma`, `migrations/` e SQL; `agente-dev-back` consome `@prisma/client`; `agente-devsecops` gerencia `infra/docker/` e `infra/terraform/`.

---

### 3.6 `agente-ux-ui` — Agente UX/UI *(Ativo)*
- **Responsabilidade:** projetar interfaces e experiências de usuário, definir padrões visuais, fluxos de navegação, acessibilidade WCAG, responsividade e componentes visuais reutilizáveis.
- **Entregáveis:** wireframes, protótipos, fluxos de navegação, Design System em `packages/ui/`, componentes visuais puros, tokens de design, especificações de interface (`docs/design/`), Storybook e diretrizes WCAG.
- **Stack:** Gemini, Antigravity, React, TypeScript, Tailwind CSS, `shadcn/ui`, Radix UI, Storybook, WCAG, Mermaid.
- **Skill ativa:** [.agents/skills/agente-ux-ui/SKILL.md](../../.agents/skills/agente-ux-ui/SKILL.md)
- **Fronteira clara:** dono de `docs/design/` e `packages/ui/`; `agente-dev-front` consome `packages/ui/` em `apps/web/src/`.

---

### 3.7 `agente-dev-back` — Agente Desenvolvedor Backend *(Ativo)*
- **Responsabilidade:** desenvolver e implementar funcionalidades backend e testes unitários iniciais consumindo `@prisma/client` e seguindo Spec/ADRs/contratos aprovados.
- **Entregáveis:** código-fonte backend (`apps/api/src/`) e testes unitários iniciais.
- **Stack:** Serena, Context7, Node.js, NestJS, TypeScript, Prisma Client, JWT, RBAC, ESLint, Prettier, REST + OpenAPI/Swagger, GraphQL, `class-validator`, `class-transformer`.
- **Skill ativa:** [.agents/skills/agente-dev-back/SKILL.md](../../.agents/skills/agente-dev-back/SKILL.md)
- **Fronteira clara:** não edita `prisma/schema.prisma` ou `migrations/` diretamente após a Onda 7 (solicita evolução ao `agente-database` via `agente-orc`).

---

### 3.8 `agente-dev-front` — Agente Desenvolvedor Frontend *(Ativo)*
- **Responsabilidade:** desenvolver e implementar páginas, fluxos, estado, formulários (Zod + React Hook Form) e consumo tipado de APIs em `apps/web/src/` utilizando os componentes de `packages/ui/`.
- **Entregáveis:** código-fonte frontend (`apps/web/src/`).
- **Stack:** Serena, Context7, React, TypeScript, Vite, Tailwind CSS, `shadcn/ui` (consumo via `packages/ui/`), ESLint, Prettier, Zod, React Hook Form.
- **Skill ativa:** [.agents/skills/agente-dev-front/SKILL.md](../../.agents/skills/agente-dev-front/SKILL.md)
- **Fronteira clara:** não redefine tokens nem primitivos do Design System em `packages/ui/` (solicita ao `agente-ux-ui`).

---

### 3.9 `agente-qa` — Agente QA *(Ativo)*
- **Responsabilidade:** criar e executar testes automatizados (unitário, componente, contrato de API, acessibilidade automatizada e E2E) e identificar defeitos.
- **Entregáveis:** suítes automatizadas e relatório de testes e cobertura em `docs/qa/`.
- **Stack:** Vitest, React Testing Library, MSW, `jest-dom`, Jest, Playwright, Newman.
- **Skill ativa:** [.agents/skills/agente-qa/SKILL.md](../../.agents/skills/agente-qa/SKILL.md)

---

### 3.10 `agente-review` — Agente Revisor *(Ativo)*
- **Responsabilidade:** avaliar qualidade, segurança, aderência arquitetural e padrões de código (somente leitura em código de produção).
- **Entregáveis:** relatório de revisão e lista priorizada de correções solicitadas em `docs/review/`.
- **Stack:** Serena, Context7, ESLint, SonarQube Community Build.
- **Skill ativa:** [.agents/skills/agente-review/SKILL.md](../../.agents/skills/agente-review/SKILL.md)

---

### 3.11 `agente-doc` — Agente Documentador *(Ativo)*
- **Responsabilidade:** consolidar a documentação técnica publicada e a documentação funcional pós-entrega da implementação.
- **Entregáveis:** portal técnico publicado (MkDocs Material + Mermaid) e guias funcionais em `docs/functional/`.
- **Stack:** Mermaid, MkDocs Material.
- **Skill ativa:** [.agents/skills/agente-doc/SKILL.md](../../.agents/skills/agente-doc/SKILL.md)

---

### 3.12 `agente-devsecops` — Agente DevSecOps *(Ativo)*
- **Responsabilidade:** gerenciar contêineres, infraestrutura como código, CI/CD, automação, segurança, ambiente local de desenvolvimento e evolução para Cloud.
- **Entregáveis:** pipelines automatizados, SAST/SCA, imagens Docker verificadas, detecção e proteção de credenciais, IaC Terraform e relatórios em `docs/security/`.
- **Stack:** Docker, `npm audit`, ESLint, GitHub Actions, Terraform, Docker Compose.
- **Skill ativa:** [.agents/skills/agente-devsecops/SKILL.md](../../.agents/skills/agente-devsecops/SKILL.md)

---

### 3.13 `agente-tech-health` — Agente de Evolução Tecnológica e Vulnerabilidades *(Ativo)*
- **Responsabilidade:** monitorar continuamente a saúde tecnológica, identificar CVEs, dependências desatualizadas e tecnologias depreciadas ou em fim de suporte (EOL), avaliar riscos e recomendar atualizações priorizadas ao `agente-po`.
- **Entregáveis:** inventário de dependências (`docs/tech-health/dependencies-inventory.json`), relatórios de vulnerabilidades, calendário EOL (`docs/tech-health/eol-calendar.md`), matriz de riscos, análise de impacto, planos de mitigação e evidências de resolução.
- **Stack:** Gemini, Antigravity, MCP, Dependabot, `npm audit`, OSV-Scanner, Trivy, Renovate, GitHub Security Advisories, GitHub Actions, Markdown, JSON.
- **Skill ativa:** [.agents/skills/agente-tech-health/SKILL.md](../../.agents/skills/agente-tech-health/SKILL.md)
- **Fronteira clara:** somente leitura em `apps/`, `packages/`, `infra/` e `.github/workflows/`; recomenda ações via `ADVISORY` ao `agente-po` e coordena automação com `agente-devsecops`.

---

### 3.14 `agente-governance` — Agente de Governança de Software *(Ativo)*
- **Responsabilidade:** garantir governança do ciclo de vida, SemVer 2.0, Conventional Commits (`commitlint`), Changesets, rastreabilidade requisito↔código, conformidade documental/arquitetural, auditoria dos 4 guardrails de aprendizagem e checklists Go/No-Go de release.
- **Entregáveis:** relatórios de governança (`docs/governance/`), `CHANGELOG.md`, histórico de versões, matrizes de auditoria, checklists de release e registros de aprovação.
- **Stack:** Gemini, Antigravity, Git, GitHub, GitHub Actions, Conventional Commits, Semantic Versioning, Changesets, `commitlint`, Turborepo, Markdown, OpenAPI/Swagger, JSON, YAML.
- **Skill ativa:** [.agents/skills/agente-governance/SKILL.md](../../.agents/skills/agente-governance/SKILL.md)
- **Fronteira clara:** somente leitura em código de negócio (`apps/`, `packages/`); distinto de `agente-orc` (coordenação tática), `agente-review` (code review de PR) e `agente-doc` (portal MkDocs).

---

### 3.15 `agente-performance` — Agente de Performance *(Ativo)*
- **Responsabilidade:** analisar, monitorar e otimizar desempenho, escalabilidade e consumo de recursos (frontend, backend, banco de dados e infraestrutura), encaminhando correções via `ADVISORY` e validando melhorias antes/depois.
- **Entregáveis:** budgets (`docs/performance/performance-budgets.json`), benchmarks, testes de carga (`tests/performance/`), relatórios k6/Lighthouse/DevTools, diagnósticos `EXPLAIN ANALYZE`/`pg_stat_statements` e métricas de recursos.
- **Stack:** Lighthouse, Chrome DevTools, k6 OSS, OpenTelemetry, PostgreSQL `EXPLAIN ANALYZE`, `pg_stat_statements`, Prometheus, Grafana OSS, Docker Compose.
- **Skill ativa:** [.agents/skills/agente-performance/SKILL.md](../../.agents/skills/agente-performance/SKILL.md)
- **Fronteira clara:** somente leitura em `apps/`, `packages/`, `apps/api/prisma/` e `infra/`; encaminha índices ao `agente-database`, ajustes de API/UI aos `agente-dev-*`/`agente-ux-ui` e stack Prometheus/Grafana/OTel ao `agente-devsecops`.

---

## 4. Roadmap de Construção (Ondas)

| Onda | Agentes | Status / Entregável |
| --- | --- | --- |
| **Onda 0 (Concluída)** | `agente-arquiteto` (Piloto) | Padrão Antigravity (`.agents/`, *Progressive Disclosure*, templates, `structurizr.ps1`) |
| **Onda 1 (Concluída)** | `agente-orc` + `agente-devsecops` | Orquestração, blueprint Turborepo, Docker Compose local, CI inicial e 7 estratégias de otimização |
| **Onda 2 (Concluída)** | `agente-dev-back` + `agente-dev-front` | Skills de implementação backend e frontend com Memória Nível 2 e scripts de verificação |
| **Onda 3 (Concluída)** | `agente-qa` + `agente-review` | Skills de QA e Review somente leitura com scripts de verificação |
| **Onda 4 (Concluída)** | `agente-doc` | Skill de documentação, `mkdocs.yml`, `docs/index.md` e `verify-docs.ps1` |
| **Fase A + Onda 5 (Concluída)** | Governança 8 → 12 + **`agente-po`** | Resolução de conflitos de fronteira (dono único) e ativação do `agente-po` (PRD, US, Backlog, GitHub Issues/Projects) |
| **Onda 6 (Concluída)** | **`agente-knowledge-rag`** | Skill ativa, migração de `memory-manager.ps1`/`retrieve-context.ps1`, índice `knowledge-index.json`, `token-budget-report.ps1` e Compose evoluído para `pgvector` + `pgAdmin` |
| **Onda 7 (Concluída)** | **`agente-database`** | Skill ativa (PostgreSQL 16 + `pgvector`, Prisma ORM/Migrate, DER Mermaid, `EXPLAIN ANALYZE`, backup), Memória Nível 2, `docs/database/README.md` e `verify-database.ps1` |
| **Onda 8 (Concluída)** | **`agente-ux-ui`** | Skill ativa (Design System `packages/ui/`, tokens Tailwind, Radix/`shadcn/ui`, Storybook, wireframes, WCAG 2.1 AA), Memória Nível 2, `docs/design/README.md` e `verify-ui-system.ps1` — 12/12 agentes ativos |
| **Blocos 1–2 (Concluídos)** | Governança, Evals, Quality Gates e Aprendizagem | Remoção de duplicidades, protocolo formal (`agent-message.schema.json`), enxugamento de memória/tokens, `run-quality-gates.ps1` (`QG-01..08`), `evaluate-agent.ps1` e 4 guardrails de aprendizagem |
| **Bloco 3 / Onda 9 (Concluída)** | **`agente-tech-health`** | Skill ativa (CVEs, inventário, EOL, riscos, `ADVISORY` ao `agente-po`), Memória Nível 2, `docs/tech-health/` e `check-tech-health.ps1` — **13/15 agentes ativos** |
| **Bloco 4 / Onda 10 (Concluída)** | **`agente-governance`** | Skill ativa (SemVer, Conventional Commits, Changesets, `CHANGELOG.md`, auditoria, 4 guardrails e checklists de release), Memória Nível 2 e `verify-governance.ps1` ativando `QG-08` — **14/15 agentes ativos** |
| **Bloco 5 / Onda 11 (Concluída)** | **`agente-performance`** | Skill ativa (Lighthouse, DevTools, k6 OSS, OpenTelemetry, `EXPLAIN ANALYZE`/`pg_stat_statements`, Prometheus, Grafana OSS), budgets, Memória Nível 2 e `run-perf-checks.ps1` integrado ao `QG-08` — **15/15 agentes ativos** |
