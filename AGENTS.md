# AGENTS.md — Governança do Workspace Multiagente

Este repositório organiza uma plataforma de engenharia de software assistida por **12 agentes especializados** no ambiente **Antigravity + Gemini + MCPs (Serena, Context7) + Turborepo + GitHub Actions**.

O **`agente-arquiteto`** é o piloto ativo que define o padrão estrutural (*Progressive Disclosure*, 3 níveis de memória, templates, referências sob demanda e scripts determinísticos) seguido por todos os demais agentes.

---

## Catálogo de Agentes (12 Papéis)

| Agente (Skill ID) | Papel | Responsabilidade Principal | Entregáveis | Status |
| --- | --- | --- | --- | --- |
| `agente-po` | Product Owner | Transformar necessidades de negócio em RF/RNF, histórias, critérios de aceite, regras de negócio, prioridades e dependências | PRD, histórias de usuário, backlog priorizado, critérios de aceite, regras de negócio e especificações funcionais | **Ativo** |
| `agente-arquiteto` | Arquiteto de Software | Interpretar requisitos formalizados e definir arquitetura | Especificação técnica, diagramas (C4 DSL + Mermaid) e ADRs | **Ativo (Piloto)** |
| `agente-orc` | Orquestrador | Coordenar o trabalho de todos os outros agentes | Planejamento, delegação inteligente, coordenação, validação e rastreabilidade | **Ativo** |
| `agente-knowledge-rag` | Knowledge & RAG | Gerenciar memória compartilhada, indexação, RAG (`pgvector`/embeddings) e otimização de tokens | Base de conhecimento estruturada, memória persistente, busca híbrida, cache e relatórios de tokens | Planejado (Onda 6) |
| `agente-database` | Engenheiro de Banco de Dados | Projetar, implementar e otimizar persistência em PostgreSQL e Prisma | Modelos de dados, DER, `schema.prisma`, migrations, índices, SQL, tuning e backup | Planejado (Onda 7) |
| `agente-ux-ui` | Designer UX/UI | Projetar interfaces, fluxos, Design System (`packages/ui/`), tokens e acessibilidade WCAG | Wireframes, fluxos, Design System (Radix/`shadcn/ui`/Storybook), tokens e diretrizes WCAG | Planejado (Onda 8) |
| `agente-dev-back` | Desenvolvedor Backend | Desenvolver funcionalidades backend (NestJS/TS/JWT/RBAC/REST/GraphQL) consumindo `@prisma/client` | Código-fonte backend (`apps/api/src/`) e testes unitários iniciais | **Ativo** |
| `agente-dev-front` | Desenvolvedor Frontend | Desenvolver aplicações web React/Vite (Zod/RHF) consumindo `packages/ui/` e contratos | Código-fonte frontend (`apps/web/src/`) | **Ativo** |
| `agente-qa` | Engenheiro de QA | Criar e executar testes unitários, componente, API e E2E para identificar defeitos | Relatório de testes e cobertura (`docs/qa/`) | **Ativo** |
| `agente-review` | Revisor de Código | Avaliar qualidade, segurança, aderência a ADRs e padrões (somente leitura em código) | Relatório de revisão e correções solicitadas (`docs/review/`) | **Ativo** |
| `agente-doc` | Documentador | Consolidar documentação técnica publicada e documentação funcional pós-entrega | Portal MkDocs Material + Mermaid e guias funcionais (`docs/functional/`) | **Ativo** |
| `agente-devsecops` | DevSecOps | Gerenciar contêineres, infraestrutura, CI/CD, automação, segurança e evolução para Cloud | Pipelines, SAST/SCA, imagens Docker verificadas, proteção de segredos e IaC Terraform | **Ativo** |

Detalhes de stack, fronteiras sem conflito, matriz de permissões e fluxo de colaboração: [docs/agents/catalogo-agentes.md](docs/agents/catalogo-agentes.md).

---

## Estrutura de Diretórios e Propriedade Exclusiva

### Customizações Antigravity (`.agents/`)
- `.agents/rules/` — regras permanentes (`always_on`) curtas e objetivas.
- `.agents/skills/<agente>/` — skills **ativas** descobertas automaticamente pelo Antigravity.
- `.agents/templates/skill-blueprint/` — blueprint, templates de handoff/memória e checklist para onboarding de novos agentes.

### Artefatos de Engenharia, Produto e Governança
- `requirements/` — PRD, histórias (`stories/`), regras de negócio e backlog priorizado (**dono:** `agente-po`).
- `docs/agents/` — catálogo multiagente, protocolo de handoff e estratégia de contexto/memória/RAG.
- `docs/knowledge/` — base de conhecimento estruturada, índices RAG e relatórios de otimização de tokens (**dono:** `agente-knowledge-rag`).
- `docs/memory/` — 3 níveis de memória (Nível 1: `global-memory.md` e `decisions-log.md`; Nível 3: `tasks/active/` e `tasks/archive/`).
- `docs/orchestration/` — planos, delegações, rastreabilidade e handoffs coordenados (**dono:** `agente-orc`).
- `docs/architecture/` — fonte única de verdade arquitetural (**dono:** `agente-arquiteto`): `specifications/`, `adr/`, `diagrams/c4/workspace.dsl`, `diagrams/exports/` (somente leitura), `diagrams/{sequence,flows,states}/`, `handoff/`.
- `docs/database/` — DER Mermaid, dicionário de dados, relatórios `EXPLAIN ANALYZE` e planos de backup (**dono:** `agente-database`).
- `docs/design/` — wireframes, fluxos de navegação, tokens e diretrizes WCAG (**dono:** `agente-ux-ui`).
- `docs/qa/` — relatórios de testes, evidências e cobertura (**dono:** `agente-qa`).
- `docs/review/` — relatórios de revisão e listas priorizadas de correções (**dono:** `agente-review`).
- `docs/security/` — relatórios de auditoria, SAST/SCA e segurança (**dono:** `agente-devsecops`).
- `docs/functional/` e `mkdocs.yml` — documentação técnica publicada e documentação funcional pós-entrega (**dono:** `agente-doc`).

### Áreas de Implementação e Operação
- `apps/api/prisma/` — `schema.prisma`, `migrations/` e scripts SQL (**dono:** `agente-database`).
- `apps/api/src/` — código backend NestJS e testes unitários iniciais (**dono:** `agente-dev-back`, consumidor de `@prisma/client`).
- `packages/ui/` — Design System, tokens Tailwind, Radix/`shadcn/ui` e Storybook (**dono:** `agente-ux-ui`).
- `apps/web/src/` — aplicação web React/Vite (**dono:** `agente-dev-front`, consumidor de `packages/ui/`).
- `packages/contracts/` e `packages/eslint-config/` — contratos e lint compartilhados (coordenados por `agente-orc`).
- `infra/` — Docker Compose local (`infra/docker/`) e Terraform (`infra/terraform/`) (**dono:** `agente-devsecops`).
- `.github/workflows/` — pipelines de governança, CI/CD e segurança (**dono:** `agente-devsecops` + gates definidos por `agente-orc`).

---

## Regras Permanentes Inegociáveis

1. **Fronteiras de escrita (Dono Único):** `agente-po`, `agente-arquiteto`, `agente-knowledge-rag`, `agente-review` e `agente-doc` **não modificam código de produção (`apps/`)**.
2. **Sem invenção:** não inventar requisitos, contratos, integrações ou resultados de ferramentas. Marcar sempre premissas como `Premissa` ou `Em Aberto`.
3. **Validação real:** nunca declarar validação concluída sem execução real da ferramenta. Classificar cada verificação como `Validado`, `Falhou`, `Pendente` ou `Não aplicável`.
4. **Handoff estruturado:** toda passagem de trabalho entre agentes deve seguir [docs/agents/protocolo-handoff.md](docs/agents/protocolo-handoff.md).
5. **Contexto mínimo e 3 níveis de memória:** seguir [docs/agents/estrategia-contexto-memoria-rag.md](docs/agents/estrategia-contexto-memoria-rag.md) — Nível 1 (`docs/memory/global-memory.md`), Nível 2 (`.agents/skills/<agente>/references/agent-memory.md`) e Nível 3 (`docs/memory/tasks/active/`, arquivada ou descartada após conclusão).
6. **Segurança desde o início:** nenhuma credencial, token ou segredo deve ser versionado no repositório.
