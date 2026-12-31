# Memória Global do Projeto (Nível 1)

- **Escopo:** Conhecimento compartilhado por todos os agentes da plataforma `development-agents`
- **Política:** Manter este documento conciso (< 150 linhas). Detalhes específicos de cada função pertencem à **Memória Especializada (Nível 2)** do respectivo agente.

---

## 1. Stack Tecnológica Oficial da Plataforma

- **Ambiente e Inteligência:** Antigravity + Gemini + Serena MCP + Context7 MCP.
- **Produto (`agente-po`):** GitHub Issues, GitHub Projects, Markdown, Mermaid, JSON, YAML (PRD, histórias INVEST, Gherkin, MoSCoW).
- **Orquestração e Monorepo (`agente-orc`):** Turborepo + GitHub Actions (`apps/api`, `apps/web`, `packages/ui`, `packages/contracts`, `packages/eslint-config`).
- **Conhecimento e RAG (`agente-knowledge-rag`):** 3 níveis de memória, índice JSON com cache SHA-256, recuperação local determinística, PostgreSQL + `pgvector` (Compose pronto), busca híbrida e otimização de tokens.
- **Banco de Dados (`agente-database`):** PostgreSQL (`16 + pgvector`), Prisma ORM/Migrate (`apps/api/prisma/`), SQL, pgAdmin, `EXPLAIN ANALYZE`.
- **UX/UI e Design System (`agente-ux-ui` — Onda 8):** React, TypeScript, Tailwind CSS, `shadcn/ui`, Radix UI, Storybook (`packages/ui/`), WCAG 2.1 AA.
- **Backend (`agente-dev-back`):** Node.js (v24+), TypeScript, NestJS, Prisma Client (`@prisma/client`), JWT, RBAC, REST + OpenAPI/Swagger, GraphQL, `class-validator`, `class-transformer`, ESLint, Prettier.
- **Frontend (`agente-dev-front`):** React, TypeScript, Vite, Tailwind CSS, consumo de `packages/ui/`, Zod, React Hook Form, ESLint, Prettier.
- **Qualidade e Revisão (`agente-qa`, `agente-review`):** Vitest, React Testing Library, MSW, `jest-dom`, Jest, Playwright, Newman, ESLint, SonarQube Community Build.
- **DevSecOps (`agente-devsecops`):** Docker, Docker Compose, GitHub Actions, Terraform, `npm audit`, ESLint.

---

## 2. Padrões Arquiteturais

- **Simplicidade e modularidade:** evitar complexidade acidental; priorizar separação clara de responsabilidades, alta coesão e baixo acoplamento.
- **Fonte Única de Verdade (SSOT):**
  - Modelo C4 oficial exclusivamente em `docs/architecture/diagrams/c4/workspace.dsl`.
  - Contratos compartilhados em `packages/contracts/` (a partir da Onda 2).
- **Rastreabilidade por ADR:** toda decisão arquitetural significativa possui ADR em `docs/architecture/adr/` com status explícito (`Proposto`, `Aceito`, `Rejeitado`, `Substituído`).
- **Desacoplamento por contratos:** backend e frontend trabalham sobre contratos explícitos (OpenAPI/Swagger, GraphQL, schemas Zod) definidos antes da implementação paralela.

---

## 3. Convenções de Código e Repositório

- **TypeScript estrito** em todo o monorepo (`strict: true`, sem `any` injustificado).
- **Formatação e lint padronizados:** ESLint + Prettier compartilhados em `packages/eslint-config/`.
- **Nomenclatura de arquivos documentais:** `kebab-case` minúsculo (`ADR-NNN-*.md`, `REQ-NNN-*.md`, `PLAN-*.md`, `TASK-*.md`, `HANDOFF-*.md`).
- **Fronteiras de escrita (Dono Único):** `agente-po`, `agente-arquiteto`, `agente-knowledge-rag`, `agente-review` e `agente-doc` nunca alteram código de produção (`apps/`); `apps/api/prisma/` pertence ao `agente-database`; `packages/ui/` pertence ao `agente-ux-ui`.

---

## 4. Regras de Segurança (*Security by Design*)

- **Zero segredos no repositório:** nunca commitar `.env`, chaves privadas, senhas, tokens ou `.tfstate`/`.tfvars` com credenciais.
- **Validação na borda:** toda entrada externa deve ser validada (`class-validator` no backend, `Zod` no frontend).
- **Autenticação e autorização explícitas:** JWT + RBAC com princípio do menor privilégio em APIs, contêineres (usuário non-root) e GitHub Actions (`permissions: contents: read`).
- **Dependências e imagens verificadas:** `npm audit --audit-level=high`, tags fixas em imagens Docker e proibição de mascarar vulnerabilidades `Críticas`/`Altas`.

---

## 5. Critérios Gerais de Qualidade

- **Validação real obrigatória:** nenhuma tarefa é concluída sem execução real dos scripts/ferramentas aplicáveis, classificando cada item como `Validado`, `Falhou`, `Pendente` ou `Não aplicável`.
- **Sem invenção:** requisitos ou integrações ausentes devem ser marcados como `Premissa` ou `Em Aberto`.
- **Handoff e memória limpa:** transições seguem `docs/agents/protocolo-handoff.md`; memórias de tarefa (Nível 3) são arquivadas ou descartadas ao concluir a tarefa.
