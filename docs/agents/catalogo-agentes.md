# Catálogo da Plataforma Multiagente

Este documento centraliza o desenho dos **8 agentes especializados** do repositório `development-agents`, tomando o **`agente-arquiteto`** como piloto estrutural.

---

## 1. Visão Geral do Ecossistema

| # | Skill ID | Nome | Status | Escopo de Escrita Principal |
| --- | --- | --- | --- | --- |
| 1 | `agente-arquiteto` | Agente Arquiteto | **Ativo (Piloto)** | `docs/architecture/` |
| 2 | `agente-orc` | Agente Orquestrador | **Ativo** | `docs/orchestration/`, configuração de coordenação |
| 3 | `agente-dev-back` | Agente Desenvolvedor Backend | **Ativo** | `apps/api/` (ou backend no monorepo), `packages/` compartilhados |
| 4 | `agente-dev-front` | Agente Desenvolvedor Frontend | **Ativo** | `apps/web/` (ou frontend no monorepo), `packages/` compartilhados |
| 5 | `agente-qa` | Agente QA | **Ativo** | Suítes de teste (integração/API/E2E) e `docs/qa/` |
| 6 | `agente-review` | Agente Revisor | **Ativo** | `docs/review/` (somente leitura em código) |
| 7 | `agente-doc` | Agente Documentador | **Ativo** | `mkdocs.yml`, `docs/index.md`, `docs/functional/` e páginas consolidadas |
| 8 | `agente-devsecops` | Agente DevSecOps | **Ativo** | `infra/`, `Dockerfile*`, `docker-compose*`, `.github/workflows/`, `docs/security/` |

---

## 2. Fluxo de Colaboração Entre Agentes

```mermaid
flowchart LR
    REQ["requirements/<br/>Requisitos de Entrada"] --> ORC["agente-orc<br/>Planejamento & Delegação"]

    ORC --> ARQ["agente-arquiteto (Piloto)<br/>Spec + C4 DSL + Mermaid + ADRs"]
    ARQ -->|"Handoff Arquitetural"| ORC

    ORC --> BACK["agente-dev-back<br/>NestJS + Prisma + Testes Unit."]
    ORC --> FRONT["agente-dev-front<br/>React + Vite + Tailwind + shadcn/ui"]
    ORC --> SEC["agente-devsecops<br/>Docker + CI/CD + Terraform + Sec"]

    BACK --> REV["agente-review<br/>ESLint + SonarQube + Qualidade"]
    FRONT --> REV

    BACK --> QA["agente-qa<br/>Vitest/Jest/RTL/MSW/Playwright/Newman"]
    FRONT --> QA

    REV -->|"Correções solicitadas"| ORC
    QA -->|"Defeitos / Evidências"| ORC

    REV -->|"Aprovado"| DOC["agente-doc<br/>MkDocs Material + Mermaid"]
    QA -->|"Aprovado"| DOC
    SEC -->|"Pipeline & Segurança OK"| ORC
    DOC -->|"Documentação Publicada"| ORC
```

---

## 3. Ficha Técnica dos Agentes

### 3.1 `agente-arquiteto` — Agente Arquiteto *(Ativo — Piloto)*
- **Responsabilidade:** interpretar requisitos funcionais e não funcionais e definir a arquitetura do sistema.
- **Entregáveis:** Especificação técnica, diagramas (Structurizr DSL C1/C2/C3 + Mermaid comportamental) e ADRs.
- **Stack:** Antigravity, Gemini, Serena, Context7, Mermaid, Structurizr DSL.
- **Skill ativa:** [.agents/skills/agente-arquiteto/SKILL.md](../../.agents/skills/agente-arquiteto/SKILL.md)
- **Entradas:** `requirements/REQ-*.md` ou enunciado do usuário; repositório existente (via Serena).
- **Saídas:** `docs/architecture/specifications/`, `docs/architecture/diagrams/c4/workspace.dsl`, `docs/architecture/diagrams/{exports,sequence,flows,states}/`, `docs/architecture/adr/`, `docs/architecture/handoff/`.

---

### 3.2 `agente-dev-back` — Agente Desenvolvedor Backend *(Ativo)*
- **Responsabilidade:** desenvolver e implementar funcionalidades backend conforme especificação técnica, ADRs e contratos definidos.
- **Entregáveis:** código-fonte backend e testes unitários iniciais.
- **Stack:** Serena, Context7, Node.js, NestJS, TypeScript, Prisma, JWT, RBAC, ESLint, Prettier, REST + OpenAPI/Swagger, GraphQL, `class-validator`, `class-transformer`.
- **Skill ativa:** [.agents/skills/agente-dev-back/SKILL.md](../../.agents/skills/agente-dev-back/SKILL.md)
- **Entradas:** handoff do `agente-arquiteto` / `agente-orc`, especificação técnica, contratos OpenAPI/GraphQL, schema de dados e ADRs aprovados.
- **Saídas:** código backend em `apps/api/`, migrações Prisma, testes unitários e evidência de lint/typecheck/build/testes.

---

### 3.3 `agente-dev-front` — Agente Desenvolvedor Frontend *(Ativo)*
- **Responsabilidade:** desenvolver e implementar interfaces e aplicações frontend com React.
- **Entregáveis:** código-fonte frontend.
- **Stack:** Serena, Context7, React, TypeScript, Vite, Tailwind CSS, shadcn/ui, ESLint, Prettier, Zod, React Hook Form.
- **Skill ativa:** [.agents/skills/agente-dev-front/SKILL.md](../../.agents/skills/agente-dev-front/SKILL.md)
- **Entradas:** handoff do `agente-arquiteto` / `agente-orc`, contratos de API (OpenAPI/GraphQL), fluxos de usuário e critérios de aceite.
- **Saídas:** código frontend em `apps/web/`, validações de formulário (Zod + React Hook Form) e evidência de lint/typecheck/build.

---

### 3.4 `agente-qa` — Agente QA *(Ativo)*
- **Responsabilidade:** criar e executar testes para garantir o funcionamento das APIs e interfaces e identificar defeitos.
- **Entregáveis:** relatório de testes e cobertura.
- **Stack:** Vitest, React Testing Library, MSW, `jest-dom`, Jest, Playwright, Newman.
- **Skill ativa:** [.agents/skills/agente-qa/SKILL.md](../../.agents/skills/agente-qa/SKILL.md)
- **Entradas:** código implementado (`agente-dev-back`, `agente-dev-front`), contratos de API, especificação técnica e critérios de aceite.
- **Saídas:** suítes automatizadas (unit/componente/API/E2E) e relatórios em `docs/qa/`.

---

### 3.5 `agente-review` — Agente Revisor *(Ativo)*
- **Responsabilidade:** avaliar qualidade, segurança, aderência arquitetural e padrões dos códigos produzidos.
- **Entregáveis:** relatório de revisão e lista priorizada de correções solicitadas.
- **Stack:** Serena, Context7, ESLint, SonarQube Community Build.
- **Skill ativa:** [.agents/skills/agente-review/SKILL.md](../../.agents/skills/agente-review/SKILL.md)
- **Entradas:** pull requests / diffs de código, especificação técnica, ADRs e resultados de análise estática.
- **Saídas:** relatório estruturado em `docs/review/` (classificando achados por severidade: Bloqueante, Alto, Médio, Baixo) sem editar código de produção diretamente.

---

### 3.6 `agente-doc` — Agente Documentador *(Ativo)*
- **Responsabilidade:** consolidar a documentação técnica publicada e a documentação funcional da implementação.
- **Entregáveis:** documentação técnica publicada e documentação funcional.
- **Stack:** Mermaid, MkDocs Material.
- **Skill ativa:** [.agents/skills/agente-doc/SKILL.md](../../.agents/skills/agente-doc/SKILL.md)
- **Entradas:** especificações técnicas, ADRs, contratos OpenAPI/GraphQL, diagramas exportados/autorais, código implementado e relatórios de QA.
- **Saídas:** portal/documentação em `docs/functional/` e estrutura MkDocs Material (`mkdocs.yml`, `requirements-docs.txt`, `docs/index.md`, páginas técnicas e guias funcionais).

---

### 3.7 `agente-devsecops` — Agente DevSecOps *(Ativo)*
- **Responsabilidade:** gerenciar contêineres, infraestrutura como código, CI/CD, automação, segurança, ambiente de desenvolvimento e evolução para Cloud.
- **Entregáveis:** pipelines automatizados, análise estática de segurança, análise de dependências, imagens Docker verificadas, detecção e proteção de credenciais e testes de segurança automatizados.
- **Stack:** Docker, `npm audit`, ESLint, GitHub Actions, Terraform, Docker Compose.
- **Skill ativa:** [.agents/skills/agente-devsecops/SKILL.md](../../.agents/skills/agente-devsecops/SKILL.md)
- **Entradas:** arquitetura alvo, requisitos não funcionais (disponibilidade, segurança, observabilidade), estrutura do monorepo e políticas de ambiente.
- **Saídas:** `Dockerfile*`, `infra/docker/docker-compose*.yml`, `infra/terraform/`, `.github/workflows/`, `.env.example` e relatórios em `docs/security/`.

---

### 3.8 `agente-orc` — Agente Orquestrador *(Ativo)*
- **Responsabilidade:** coordenar o trabalho de todos os demais agentes ao longo do ciclo completo de entrega.
- **Entregáveis:** planejamento, delegação, coordenação, validação entre etapas e rastreabilidade ponta a ponta.
- **Stack:** GitHub Actions, Turborepo, MCP.
- **Skill ativa:** [.agents/skills/agente-orc/SKILL.md](../../.agents/skills/agente-orc/SKILL.md)
- **Entradas:** requisitos de negócio, backlog/demandas e handoffs de saída de cada agente especialista.
- **Saídas:** planos de execução, matriz de delegação, status consolidado e rastreabilidade em `docs/orchestration/`.

---

## 4. Ordem Recomendada de Construção (Ondas)

Para minimizar retrabalho e validar integrações incrementalmente:

| Onda | Agentes | Objetivo da Onda |
| --- | --- | --- |
| **Onda 0 (Concluída)** | `agente-arquiteto` (Piloto) | Validar padrão Antigravity (`.agents/`, *Progressive Disclosure*, templates, validação local) |
| **Onda 1 (Concluída)** | `agente-orc` + `agente-devsecops` (base local/CI) | Estabelecer orquestração, blueprint Turborepo, Docker Compose local e CI inicial |
| **Onda 2 (Concluída)** | `agente-dev-back` + `agente-dev-front` | Skills de implementação backend (NestJS/Prisma) e frontend (React/Vite/shadcn/ui) ativas com Memória Nível 2 e scripts de verificação |
| **Onda 3 (Concluída)** | `agente-qa` + `agente-review` | Skills de QA (Vitest/RTL/MSW/Jest/Playwright/Newman) e Review somente leitura (Serena/Context7/ESLint/SonarQube) ativas com Memória Nível 2 e scripts de verificação |
| **Onda 4 (Concluída)** | `agente-doc` | Skill de documentação técnica e funcional (MkDocs Material + Mermaid) ativa com `mkdocs.yml`, Memória Nível 2 e script `verify-docs.ps1` (8/8 agentes ativos) |

---

## 5. Observação de Alinhamento Tecnológico

- O piloto `agente-arquiteto` foi estruturado de forma **agnóstica à stack** em `.agents/skills/agente-arquiteto/SKILL.md`.
- Os artefatos de exemplo existentes em `docs/architecture/` (Sistema de Gerenciamento de Pedidos em Java/Spring Boot) serviram para validar o fluxo do piloto (Structurizr DSL + Context7 + ADRs). Para novos projetos voltados aos agentes desta plataforma, o `agente-arquiteto` deve considerar a stack alvo definida acima (**TypeScript / Node.js / NestJS / Prisma / React / Vite / Turborepo**), salvo requisito explícito em contrário.
