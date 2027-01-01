# Manual Prático de Uso — Plataforma Multiagente (15 Agentes)

Este manual explica, passo a passo, como utilizar os **15 agentes especializados** do repositório `development-agents` para conceber, arquitetar, implementar, testar, documentar e liberar **novas aplicações** de ponta a ponta com previsibilidade, segurança e baixo consumo de tokens.

---

## 1. Visão Geral do que Já Está Pronto

O repositório já possui toda a fundação operacional validada:

- **15 agentes ativos** descobertos automaticamente pelo Antigravity em `.agents/skills/<agente>/SKILL.md` (modelo *Progressive Disclosure*).
- **Regras permanentes enxutas (`always_on`):** `AGENTS.md`, `.agents/rules/arquitetura.md` e `.agents/rules/governanca-multiagente.md` (~2.200 tokens totais).
- **Arquitetura de Memória em 3 Níveis + RAG local:**
  - **Nível 1 (Global):** `docs/memory/global-memory.md` e `docs/memory/decisions-log.md`.
  - **Nível 2 (Especializada):** `.agents/skills/<agente>/references/agent-memory.md` (carregada só quando aquele agente atua).
  - **Nível 3 (Tarefa — Efêmera):** `docs/memory/tasks/active/TASK-*.md` (arquivada ou descartada ao concluir).
- **Protocolo Formal de Comunicação:** [protocolo-comunicacao.md](protocolo-comunicacao.md) + schema `.agents/schemas/agent-message.schema.json` + regra anti-loop (`rework_cycle >= 2` → `ESCALATION`).
- **8 Quality Gates Automatizados (`QG-01..QG-08`):** executáveis localmente via `scripts/run-quality-gates.ps1` e automaticamente no GitHub Actions.
- **Avaliação de Agentes (Evals) e Aprendizagem Controlada (4 Guardrails):** em `docs/evals/` e `docs/memory/learning/`.

---

## 2. Pré-Requisitos e Preparação do Ambiente Local

### 2.1 Ferramentas Locais (Windows)

| Ferramenta | Uso na Plataforma | Como Verificar |
| --- | --- | --- |
| **Antigravity + Gemini + Serena + Context7** | Execução dos agentes, análise simbólica e docs oficiais | MCPs conectados no Antigravity |
| **Git + GitHub CLI (`gh`)** | Versionamento, Conventional Commits, Issues/Projects e Actions | `git --version` e `gh auth status` |
| **Node.js `v24+` e `npm`** | Monorepo Turborepo, NestJS, React/Vite, QA e Lint | `node -v` e `npm.cmd -v` |
| **Docker Desktop** | PostgreSQL 16 + `pgvector` e `pgAdmin` local | `docker --version` e `docker compose version` |
| **Java 26 + Structurizr WAR** | Validação, inspeção e exportação C4 (`C:\Tools\Structurizr\structurizr.war`) | `powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-arquiteto/scripts/structurizr.ps1" -Action version` |
| **Python `3.12+` (Opcional local)** | Preview local do portal MkDocs Material | `python --version` |

> **Dica Windows PowerShell:** quando a política local bloquear `npm.ps1`, use sempre `npm.cmd` e `npx.cmd` (todos os scripts dos agentes já tratam isso automaticamente em Windows e Linux).

### 2.2 Subindo a Infraestrutura Local (PostgreSQL + `pgvector`)

1. Copie `.env.example` na raiz para `.env` (nunca versione o `.env`) e defina senhas locais:
   ```powershell
   Copy-Item .env.example .env
   ```
2. Suba o banco local PostgreSQL 16 + `pgvector`:
   ```powershell
   docker compose --env-file .env -f infra/docker/docker-compose.local.yml up -d
   ```
3. Se quiser também a interface **pgAdmin** (`http://127.0.0.1:5050`):
   ```powershell
   docker compose --env-file .env --profile tools -f infra/docker/docker-compose.local.yml up -d
   ```

### 2.3 Preview Local do Portal de Documentação (Opcional)

```powershell
python -m venv .venv
.\.venv\Scripts\pip install -r requirements-docs.txt
.\.venv\Scripts\mkdocs build --strict
.\.venv\Scripts\mkdocs serve
```

---

## 3. Como Iniciar uma Nova Aplicação (2 Formas de Usar Este Repositório)

Escolha o modelo que melhor se encaixa no seu projeto antes de disparar o primeiro agente:

### Opção A — Desenvolver o Produto Diretamente Neste Monorepo
Ideal para seu primeiro produto ou quando quiser tudo integrado aqui mesmo:
- O código de aplicação entra nas pastas já reservadas no [Blueprint do Monorepo](../orchestration/monorepo-blueprint.md):
  - `apps/api/prisma/` (`agente-database`) e `apps/api/src/` (`agente-dev-back`)
  - `packages/ui/` (`agente-ux-ui`) e `apps/web/src/` (`agente-dev-front`)
  - `packages/contracts/` e `packages/eslint-config/` (coordenados por `agente-orc`)
- Antes de iniciar um produto real, você pode arquivar ou substituir o exemplo piloto de *Pedidos* em `docs/architecture/` pelo seu novo domínio.

### Opção B — Usar Este Repositório Como Template para Cada Novo Produto (Recomendado em Escala)
Ideal quando você for desenvolver múltiplos sistemas independentes:
1. Crie um novo repositório a partir desta base (ou copie os diretórios de plataforma: `AGENTS.md`, `.agents/`, `scripts/`, `.github/workflows/`, `infra/`, `mkdocs.yml`, `requirements-docs.txt`, `.env.example`, `.gitignore`, `docs/agents/`, `docs/memory/global-memory.md` e estrutura vazia de `requirements/` e `docs/`).
2. Limpe os artefatos do exemplo piloto de *Pedidos* (`docs/architecture/specifications/`, `docs/architecture/adr/`, `docs/architecture/diagrams/`).
3. Rode `scripts/run-quality-gates.ps1 -WriteReport` para confirmar que o novo repositório nasceu 100% verde.

---

## 4. Como Acionar os Agentes no Antigravity

Você pode acionar os agentes de duas formas no chat do Antigravity:

1. **Modo Orquestrado (recomendado para iniciativas novas ou features completas):**
   Comece sempre pelo **`agente-po`** (para formalizar o negócio) e depois acione o **`agente-orc`**, que decide automaticamente quais especialistas chamar, em que ordem, cria a Memória de Tarefa (Nível 3) e controla os handoffs.
2. **Modo Direto (para tarefas pontuais e rápidas):**
   Cite explicitamente o nome da skill no seu prompt (ex.: *"Ative a skill `agente-database` e crie a migration para..."*). O Antigravity carrega apenas aquele `SKILL.md` + sua Memória Nível 2, mantendo o consumo de tokens mínimo.

> **Regra de Ouro:** abra **uma nova conversa** (ou use `/compact`) ao trocar de fase grande do projeto. Como toda decisão fica persistida em `requirements/`, `docs/architecture/`, `docs/memory/` e nos handoffs, o próximo agente não depende do histórico bruto da conversa anterior.

---

## 5. Jornada Ponta a Ponta — Do Zero até a Release `v1.0.0`

```mermaid
flowchart LR
    F1["Fase 1: Produto<br/>agente-po"] --> F2["Fase 2: Plano<br/>agente-orc"]
    F2 --> F3A["Fase 3A: Arquitetura<br/>agente-arquiteto"]
    F2 --> F3B["Fase 3B: UX/UI<br/>agente-ux-ui"]
    F3A --> F4A["Fase 4A: Dados<br/>agente-database"]
    F3A --> F4B["Fase 4B: Infra/CI<br/>agente-devsecops"]
    F4A --> F5A["Fase 5A: Backend<br/>agente-dev-back"]
    F3B --> F5B["Fase 5B: Frontend<br/>agente-dev-front"]
    F5A --> F6["Fase 6: QA + Review +<br/>Tech-Health + Perf"]
    F5B --> F6
    F6 --> F7["Fase 7: Docs<br/>agente-doc"]
    F7 --> F8["Fase 8: Release & Memória<br/>agente-governance +<br/>agente-knowledge-rag"]
```

Abaixo estão **todas as 8 fases** com o que fazer, **prompts prontos para copiar e adaptar**, artefatos gerados e ponto de decisão humana.

---

### Fase 1 — Descoberta de Produto e Requisitos (`agente-po`)

**Objetivo:** transformar sua ideia de negócio em PRD, histórias de usuário (INVEST), critérios de aceite (Gherkin), regras de negócio e backlog priorizado (MoSCoW).

**Prompt de exemplo:**
```text
Ative a skill agente-po.

Quero desenvolver uma aplicação chamada "<Nome do Produto>".
Objetivo de negócio: <descreva o problema e o público-alvo>.
Perfis de usuário: <ex.: Cliente, Administrador>.
Funcionalidades iniciais desejadas:
1. <funcionalidade 1>
2. <funcionalidade 2>
3. <funcionalidade 3>
Restrições conhecidas: <ex.: LGPD, login com e-mail/senha ou OAuth2, prazo do MVP>.

Crie o PRD-001 em requirements/, fatie em histórias US-001..US-NNN com critérios de aceite em Gherkin, gere o backlog priorizado (MoSCoW) e rode validate-requirements.ps1.
Marque qualquer ponto não informado como Premissa ou Em Aberto e me liste as perguntas críticas antes de avançarmos.
```

- **Saídas esperadas:** `requirements/PRD-001-<slug>.md`, `requirements/stories/US-*.md`, `requirements/backlog.md` (e opcionalmente `backlog.json`).
- **Seu papel (Gate Humano):** responder às questões `Em Aberto` e confirmar as prioridades `Must` do MVP.
- **Opcional:** pedir ao `agente-po` para sincronizar as histórias em GitHub Issues/Projects (ele pedirá sua confirmação antes de escrever no GitHub remoto).

---

### Fase 2 — Planejamento Técnico e Orquestração (`agente-orc`)

**Objetivo:** transformar o backlog priorizado pelo `agente-po` em um plano técnico de execução, grafo de dependências, Memória de Tarefa (Nível 3) e handoffs formais.

**Prompt de exemplo:**
```text
Ative a skill agente-orc.

Com base em requirements/PRD-001-<slug>.md e requirements/backlog.md:
1. Crie o plano de execução (PLAN-001) e a matriz de rastreabilidade (TRACE-001) em docs/orchestration/.
2. Aplique a Matriz de Delegação Inteligente indicando a sequência exata e o que pode rodar em paralelo.
3. Crie a Memória de Tarefa (Nível 3) para o primeiro bloco (Arquitetura + UX/UI) via memory-manager.ps1 e emita os handoffs formais com correlation_id.
4. Valide com check-orchestration.ps1 e validate-messages.ps1.
```

- **Saídas esperadas:** `docs/orchestration/PLAN-001-*.md`, `docs/orchestration/TRACE-001-*.md`, `docs/memory/tasks/active/TASK-001-*.md`, `docs/orchestration/handoffs/HANDOFF-*.md`.

---

### Fase 3 — Arquitetura e UX/UI em Paralelo (`agente-arquiteto` + `agente-ux-ui`)

Com os requisitos fechados, arquitetura e design trabalham em paralelo sem conflito.

#### 3A. Arquitetura (`agente-arquiteto`)
```text
Ative a skill agente-arquiteto.

Leia o handoff recebido e requirements/PRD-001-<slug>.md.
Considerando a stack oficial em docs/memory/global-memory.md (Monorepo Turborepo, NestJS, Prisma, PostgreSQL, React/Vite, packages/ui):
1. Elabore a Especificação Técnica em docs/architecture/specifications/<sistema>-spec.md.
2. Atualize o modelo C4 oficial em docs/architecture/diagrams/c4/workspace.dsl (C1, C2 e C3) e rode structurizr.ps1 -Action all.
3. Crie os diagramas comportamentais Mermaid necessários em docs/architecture/diagrams/sequence/ e states/.
4. Registre os ADRs estruturais em docs/architecture/adr/ (com status Proposto para minha aprovação).
5. Prepare o handoff para agente-database e agente-dev-back.
```

> **Gate Humano Obrigatório:** revise os ADRs criados (`status: Proposto`) e confirme explicitamente quais decisões passam para `Aceito` antes de iniciar código.

#### 3B. UX/UI e Design System (`agente-ux-ui`)
```text
Ative a skill agente-ux-ui.

Leia requirements/stories/US-001..US-NNN e o handoff do agente-orc.
1. Crie os fluxos de navegação (Mermaid), wireframes estruturados e especificações de interface (incluindo estados loading/empty/error e breakpoints) em docs/design/.
2. Defina os tokens semânticos de design e o checklist WCAG 2.1 AA.
3. Quando o monorepo Turborepo estiver inicializado, implemente os componentes apresentacionais puros (Radix UI + shadcn/ui + Tailwind + Storybook) em packages/ui/ e valide com verify-ui-system.ps1.
```

---

### Fase 4 — Banco de Dados e Base de Monorepo/CI (`agente-database` + `agente-devsecops`)

#### 4A. Inicialização do Monorepo e Infraestrutura (`agente-orc` + `agente-devsecops`)
No primeiro ciclo de um produto novo, peça ao `agente-orc` + `agente-devsecops` para preparar a estrutura física do monorepo descrita em `docs/orchestration/monorepo-blueprint.md`:

```text
Ative as skills agente-orc e agente-devsecops.

Seguindo docs/orchestration/monorepo-blueprint.md e os ADRs aprovados:
1. Inicialize a estrutura raiz do monorepo Turborepo (package.json workspaces, turbo.json, packages/eslint-config, packages/contracts) e o scaffolding base de apps/api, apps/web e packages/ui.
2. Ajuste infra/docker/docker-compose.local.yml e .env.example se houver novos serviços/variáveis.
3. Configure os Dockerfiles multi-stage (non-root) e o workflow de CI do monorepo em .github/workflows/.
4. Valide com devsecops-check.ps1 -Action all.
```

#### 4B. Modelagem de Dados e Prisma (`agente-database`)
```text
Ative a skill agente-database.

Com base na Especificação Técnica e ADRs aprovados:
1. Documente o DER (Mermaid erDiagram), dicionário de dados, índices planejados e estratégia de backup em docs/database/.
2. Implemente apps/api/prisma/schema.prisma (lendo exclusivamente env("DATABASE_URL")) e gere a migration inicial em apps/api/prisma/migrations/.
3. Valide com verify-database.ps1 -Action all e emita o handoff para o agente-dev-back consumir o @prisma/client.
```

---

### Fase 5 — Implementação Paralela (`agente-dev-back` + `agente-dev-front`)

Com contratos (`packages/contracts/`), `schema.prisma` (`agente-database`) e `packages/ui/` (`agente-ux-ui`) prontos, backend e frontend avançam em paralelo!

#### 5A. Backend (`agente-dev-back`)
```text
Ative a skill agente-dev-back.

Leia a Memória de Tarefa (Nível 3), o handoff do agente-database e os contratos em packages/contracts/.
Implemente as histórias US-001 e US-002 em apps/api/src/ (NestJS, DTOs com class-validator/class-transformer, JWT + RBAC, documentação OpenAPI/Swagger ou GraphQL, consumindo @prisma/client sem editar apps/api/prisma/).
Escreva os testes unitários iniciais dos serviços e guards.
Ao final, valide com verify-backend.ps1 e prepare o handoff para agente-qa e agente-review.
```

#### 5B. Frontend (`agente-dev-front`)
```text
Ative a skill agente-dev-front.

Leia a Memória de Tarefa (Nível 3), as especificações em docs/design/ e os contratos em packages/contracts/.
Implemente as telas e fluxos das histórias US-001 e US-002 em apps/web/src/ (React, TypeScript, Vite, Tailwind, React Hook Form + Zod), consumindo os componentes visuais de packages/ui/ sem recriar primitivos base.
Garanta estados de loading, empty, error e tratamento de 401/403.
Ao final, valide com verify-frontend.ps1 e prepare o handoff para agente-qa e agente-review.
```

---

### Fase 6 — Validação de Qualidade, Revisão, Saúde Tecnológica e Performance

Execute em paralelo sobre o código compilado e testável:

#### 6A. QA e Cobertura (`agente-qa`)
```text
Ative a skill agente-qa.

Valide as histórias US-001 e US-002 usando os critérios de aceite Gherkin em requirements/stories/.
1. Crie/execute testes de integração/API (Jest/Newman), componente frontend (Vitest + RTL + jest-dom + MSW) e E2E dos fluxos críticos (Playwright).
2. Rode run-qa-checks.ps1 -Action all e publique o relatório em docs/qa/QA-REPORT-<data>-<escopo>.md.
3. Se houver defeito bloqueante/alto, emita mensagem REJECTION ao agente-orc com passos de reprodução.
```

#### 6B. Code Review Somente Leitura (`agente-review`)
```text
Ative a skill agente-review.

Revise as alterações das histórias US-001 e US-002 (modo estritamente somente leitura em código).
1. Execute run-review-checks.ps1 -Action all (diff, ESLint, SonarQube quando configurado).
2. Avalie aderência aos ADRs, segurança OWASP (JWT/RBAC, BOLA/IDOR, XSS, validação de borda) e manutenibilidade via Serena/Context7.
3. Publique o parecer (Aprovado / Aprovado com Ressalvas / Reprovado) em docs/review/REVIEW-<data>-<escopo>.md.
```

> **Como funciona o Loop de Correção:** se `agente-qa` ou `agente-review` devolverem `REJECTION`, você aciona `agente-orc` (ou direto o `agente-dev-back`/`agente-dev-front` apontando o relatório em `docs/qa/` ou `docs/review/`). Se uma mesma falha bater **`rework_cycle >= 2`**, o protocolo exige **`ESCALATION`** para você decidir se há problema de requisito ou arquitetura.

#### 6C. Saúde Tecnológica (`agente-tech-health`) e Performance (`agente-performance`)
Acione antes de cada release (ou periodicamente):
```text
Ative a skill agente-tech-health.
Execute check-tech-health.ps1 -Action all -WriteInventory, audite CVEs/obsolescência/EOL e emita ADVISORY ao agente-po para qualquer risco alto ou dependência próxima do EOL.
```
```text
Ative a skill agente-performance.
Defina/execute testes de carga k6 (tests/performance/), auditoria Lighthouse e análise de queries lentas (EXPLAIN ANALYZE / pg_stat_statements). Publique o relatório em docs/performance/ e envie ADVISORY ao agente dono de cada gargalo encontrado.
```

---

### Fase 7 — Consolidação da Documentação Publicada (`agente-doc`)

```text
Ative a skill agente-doc.

Consolide a documentação técnica e funcional das histórias US-001 e US-002 já validadas por QA e Review:
1. Crie os guias funcionais orientados ao usuário/negócio em docs/functional/ (com fluxos Mermaid).
2. Atualize a navegação em mkdocs.yml e docs/index.md (sem criar links apontando para fora de docs/).
3. Valide com verify-docs.ps1 -Action all (nav, links strict, Mermaid e build).
```

---

### Fase 8 — Auditoria de Release, Changelog e Higiene de Memória (`agente-governance` + `agente-knowledge-rag`)

#### 8A. Governança e Release Go/No-Go (`agente-governance`)
```text
Ative a skill agente-governance.

Execute a auditoria de release para a versão v0.1.0:
1. Rode scripts/run-quality-gates.ps1 -WriteReport e verify-governance.ps1 -Action all.
2. Atualize CHANGELOG.md seguindo Keep a Changelog / SemVer e gere o checklist Go/No-Go em docs/governance/RELEASE-v0.1.0.md.
3. Apresente o parecer final e aguarde minha aprovação humana antes de criar tag ou publicar release.
```

#### 8B. Higiene de Memória e Índice RAG (`agente-knowledge-rag`)
Ao encerrar cada bloco de entrega:
```text
Ative a skill agente-knowledge-rag.

1. Arquive (ou descarte) as memórias de tarefa concluídas em docs/memory/tasks/active/ via memory-manager.ps1.
2. Atualize docs/memory/decisions-log.md com os marcos validados.
3. Reconstrua o índice e audite o orçamento de tokens rodando build-knowledge-index.ps1 e token-budget-report.ps1 -WriteReport -Strict.
```

---

## 6. Guia Rápido — Qual Agente Chamar em Cada Situação?

| Situação do Dia a Dia | Agente(s) a Acionar | Agentes Dispensados |
| --- | --- | --- |
| Tenho uma nova ideia / quero definir escopo e histórias | `agente-po` | Todos os técnicos |
| Quero planejar e distribuir uma sprint / entrega grande | `agente-orc` | — (ele delega) |
| Preciso definir arquitetura, C4 ou decisão estrutural (ADR) | `agente-arquiteto` | `dev-*`, `qa`, `doc` |
| Preciso modelar tabelas, criar migration Prisma ou índice SQL | `agente-database` | `ux-ui`, `dev-front` |
| Preciso criar/evoluir componentes visuais, tokens ou WCAG | `agente-ux-ui` | `database`, `dev-back` |
| Preciso implementar endpoint NestJS (schema já pronto) | `agente-dev-back` → `agente-qa` + `agente-review` | `po`, `arquiteto`, `database`, `ux-ui`, `dev-front` |
| Preciso criar/ajustar tela React (Design System pronto) | `agente-dev-front` → `agente-qa` + `agente-review` | `po`, `arquiteto`, `database`, `dev-back` |
| Bug isolado em uma API sem mudar banco nem contrato | `agente-dev-back` → `agente-qa` → `agente-review` | Todos os demais |
| Tela ou endpoint está lento / alto consumo de CPU ou RAM | `agente-performance` → `ADVISORY` ao dono do gargalo | `po`, `doc` |
| Alerta de vulnerabilidade (CVE) ou biblioteca desatualizada | `agente-tech-health` → `ADVISORY` ao `agente-po` | `ux-ui`, `doc` |
| Ajuste de Docker, Compose, Terraform ou GitHub Actions | `agente-devsecops` | `po`, `ux-ui`, `dev-*`, `qa` |
| Quero atualizar o portal MkDocs / guias funcionais | `agente-doc` | `dev-*`, `database`, `qa` |
| Quero auditar commits, gerar `CHANGELOG.md` e validar release | `agente-governance` | `dev-*`, `ux-ui`, `database` |
| Quero otimizar tokens, buscar contexto ou limpar memórias | `agente-knowledge-rag` | Todos os demais |

---

## 7. Mapa Rápido de Dono Único (Quem Edita o Quê)

| Diretório / Artefato | Dono Exclusivo | Demais Agentes |
| --- | --- | --- |
| `requirements/` | `agente-po` | Somente leitura |
| `docs/architecture/` (`c4/workspace.dsl`, ADRs, Specs) | `agente-arquiteto` | Somente leitura |
| `docs/orchestration/` + coordenação raiz Turborepo | `agente-orc` | Consulta / handoff |
| `docs/knowledge/`, `docs/memory/`, `.serena/memories/` | `agente-knowledge-rag` | Leitura / solicita via script |
| `docs/database/`, `apps/api/prisma/` (`schema.prisma`, `migrations/`) | `agente-database` | `agente-dev-back` consome `@prisma/client` |
| `docs/design/`, `packages/ui/` (Design System + Storybook) | `agente-ux-ui` | `agente-dev-front` consome `packages/ui/` |
| `apps/api/src/` | `agente-dev-back` | `qa`/`review` leem; `qa` escreve testes |
| `apps/web/src/` | `agente-dev-front` | `qa`/`review` leem; `qa` escreve testes |
| `tests/` e `docs/qa/` | `agente-qa` (`tests/performance/` → `agente-performance`) | Somente leitura |
| `docs/review/` | `agente-review` | Somente leitura em código |
| `mkdocs.yml`, `docs/index.md`, `docs/functional/` | `agente-doc` | Somente leitura em código e C4 |
| `infra/`, `Dockerfile*`, `.github/workflows/`, `docs/security/` | `agente-devsecops` | Coopera via handoff |
| `docs/tech-health/` | `agente-tech-health` | Somente leitura em código/pipelines |
| `docs/governance/`, `CHANGELOG.md`, `.changeset/` | `agente-governance` | Somente leitura em código |
| `docs/performance/`, `tests/performance/` | `agente-performance` | Somente leitura em código/DDL/infra |

---

## 8. Comandos Essenciais do Dia a Dia (Execução Determinística)

### Quality Gates Unificados (`QG-01..QG-08`)
```powershell
# Rodar todos os 8 gates e gerar docs/governance/quality-gates-report.json
powershell -ExecutionPolicy Bypass -File "scripts/run-quality-gates.ps1" -WriteReport

# Incluir validação local do Structurizr DSL no QG-04
powershell -ExecutionPolicy Bypass -File "scripts/run-quality-gates.ps1" -WriteReport -IncludeStructurizr

# Rodar apenas gates específicos (ex.: antes de um commit rápido)
powershell -ExecutionPolicy Bypass -File "scripts/run-quality-gates.ps1" -Gates "QG-01,QG-02,QG-03,QG-07"
```

### Memória em 3 Níveis, RAG Local e Orçamento de Tokens
```powershell
# Criar memória de tarefa (Nível 3)
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/memory-manager.ps1" -Action create -TaskId 001 -Title "Auth JWT e RBAC" -Agent "agente-dev-back"

# Arquivar ou descartar memória de tarefa ao concluir
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/memory-manager.ps1" -Action archive -TaskId 001
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/memory-manager.ps1" -Action discard -TaskId 001

# Buscar apenas os trechos relevantes (RAG local determinístico)
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/retrieve-context.ps1" -Query "jwt rbac prisma" -Scope all -MaxResults 5

# Atualizar índice JSON e verificar teto de tokens (-Strict falha se estourar a meta)
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/build-knowledge-index.ps1"
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/token-budget-report.ps1" -WriteReport -Strict
```

### Avaliação de Agentes (Evals) e Aprendizagem Controlada (4 Guardrails)
```powershell
# Avaliar prontidão de todos os 15 agentes (nota mínima 80/100)
powershell -ExecutionPolicy Bypass -File ".agents/evals/scripts/evaluate-agent.ps1" -Agent all -WriteScorecard

# Auditar se um agente respeitou suas fronteiras de escrita após uma tarefa
powershell -ExecutionPolicy Bypass -File ".agents/evals/scripts/evaluate-agent.ps1" -Agent agente-dev-back -ChangedFiles "apps/api/src/orders/orders.service.ts"

# Validar propostas de nova regra contra os 4 Guardrails obrigatórios
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/validate-learning-proposal.ps1"
```

---

## 9. Como Evoluir Regras com Segurança (Aprendizagem Contínua)

Sempre que um problema recorrente surgir durante o desenvolvimento e você (ou um agente) quiser criar uma nova regra permanente:

1. Crie uma proposta `docs/memory/learning/proposals/LPROP-NNN-<slug>.md` baseada no template `.agents/templates/skill-blueprint/learning-proposal.template.md`.
2. Preencha os **4 Guardrails obrigatórios**:
   - **Guardrail 1 (Evidência):** aponte em `evidence_refs` o arquivo real que prova o funcionamento da solução (relatório QA/Review/Perf ou `quality-gates-report.json`).
   - **Guardrail 2 (Validação Técnica):** execute os Quality Gates (`quality_gates_passed: true`) e obtenha revisão técnica (`agente-review`, `agente-arquiteto` ou `agente-governance`).
   - **Guardrail 3 (Ausência de Conflito):** verifique conflitos contra ADRs, dono único e orçamento de tokens (`conflict_check_status: no_conflict`).
   - **Guardrail 4 (Aprovação Global):** se a regra alterar `AGENTS.md`, `.agents/rules/*.md` ou `docs/memory/global-memory.md`, registre sua aprovação humana explícita (`human_approval_status: approved`, `approved_by`, `approved_at`).
3. Valide com `validate-learning-proposal.ps1`. Somente após `VALIDADO`, promova a regra e mova a proposta para `docs/memory/learning/approved/` atualizando `learning-log.md`.

---

## 10. Boas Práticas e Troubleshooting Rápido

### O que SEMPRE fazer
- **Comece pelo `agente-po`:** requisitos claros evitam 80% do retrabalho de arquitetura, banco e código.
- **Respeite o dono único:** se estiver com o `agente-dev-back` e perceber que precisa de uma coluna nova no banco, troque para o `agente-database` (não force o backend a editar `schema.prisma`).
- **Use Conventional Commits:** `feat(orders): ...`, `fix(auth): ...`, `docs(manual): ...`, `ci(gates): ...` — o `agente-governance` e o `QG-08` validam isso automaticamente.
- **Rode `scripts/run-quality-gates.ps1 -WriteReport` antes de dar `git push`:** garante que o GitHub Actions passe verde na primeira tentativa.

### Soluções Rápidas para Problemas Comuns

| Sintoma | Causa Provável | Solução |
| --- | --- | --- |
| `mkdocs build --strict` falha no CI | Link quebrado em `docs/` ou link relativo apontando para fora de `docs/` (ex.: `../../.agents/...`) | Rode `verify-docs.ps1 -Action links`; use código inline (`` `.agents/...` ``) para caminhos fora de `docs/` |
| `npm : execução de scripts desabilitada` no Windows | ExecutionPolicy bloqueia `npm.ps1` | Use `npm.cmd` / `npx.cmd` ou os scripts `.ps1` dos agentes |
| `QG-02` falha no modo `-Strict` | `AGENTS.md`, `.agents/rules/`, `global-memory.md` ou algum `SKILL.md` estourou o teto de tokens | Rode `token-budget-report.ps1` para ver o arquivo exato e mova detalhes para `references/` |
| `docker compose` reclama de `POSTGRES_PASSWORD` | Arquivo `.env` não existe na raiz ou senha não definida | Copie `.env.example` para `.env` e passe `--env-file .env` |
| `Structurizr` exibe warning no Java 26 | Mutação reflexiva do Jackson | Use sempre `.agents/skills/agente-arquiteto/scripts/structurizr.ps1` (já aplica `--enable-final-field-mutation=ALL-UNNAMED`) |
