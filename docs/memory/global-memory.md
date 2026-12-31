# Memória Global do Projeto (Nível 1)

- **Escopo:** Conhecimento transversal compartilhado por todos os agentes.
- **Política:** Manter conciso (≤ 750 tokens). Listas detalhadas de bibliotecas/ferramentas de cada função residem exclusivamente na **Memória Especializada (Nível 2)** de cada agente.

---

## 1. Stack Macro da Plataforma

- **Plataforma de Agentes:** Antigravity + Gemini + Serena MCP + Context7 MCP.
- **Monorepo e CI/CD:** Turborepo (`apps/api`, `apps/web`, `packages/{ui,contracts,eslint-config}`) + GitHub Actions.
- **Aplicação e Dados:** TypeScript (`strict`), Node.js (`v24+`), NestJS + Prisma, React + Vite + Tailwind/Radix, PostgreSQL 16 + `pgvector`.
- **Arquitetura, Docs e Infra:** Structurizr DSL (C4 SSOT), Mermaid, MkDocs Material, Docker/Compose e Terraform.

## 2. Padrões Arquiteturais e Dono Único

- **Simplicidade e baixo acoplamento:** separação clara de responsabilidades e contratos explícitos (OpenAPI/GraphQL/Zod) antes da implementação paralela.
- **Fonte Única de Verdade (SSOT):** C4 em `docs/architecture/diagrams/c4/workspace.dsl`; ADRs em `docs/architecture/adr/` (`Proposto` → aprovação explícita); schema Prisma em `apps/api/prisma/` (`agente-database`); Design System em `packages/ui/` (`agente-ux-ui`).

## 3. Convenções Globais

- TypeScript estrito (`strict: true`, sem `any` injustificado) com ESLint + Prettier compartilhados.
- Arquivos documentais em `kebab-case` com prefixos rastreáveis (`PRD-NNN`, `US-NNN`, `ADR-NNN`, `TASK-NNN`, `MSG-*`).
- No Windows PowerShell local, invocar `npm.cmd`/`npx.cmd` via scripts determinísticos de cada skill.

## 4. Segurança (*Security by Design*)

- Zero segredos versionados (`.env`, chaves, senhas ou `.tfstate`).
- Validação obrigatória na borda, JWT + RBAC (*deny-by-default* + ownership), contêineres non-root e GitHub Actions com `permissions: contents: read`.
- Vulnerabilidades `Críticas`/`Altas` nunca são mascaradas ou ignoradas sem aprovação explícita.

## 5. Qualidade e Ciclo de Memória

- Toda verificação exige execução real (`Validado`, `Falhou`, `Pendente`, `Não aplicável`).
- Memórias de tarefa (Nível 3) são efêmeras (TTL 7 dias) e devem ser arquivadas ou descartadas ao concluir.
- Alterações em regras globais ou nesta Memória Nível 1 exigem evidência, validação técnica, ausência de conflito e aprovação humana explícita.
