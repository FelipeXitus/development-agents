# AGENTS.md — Governança do Workspace Multiagente

Este repositório organiza uma plataforma de engenharia de software assistida por múltiplos agentes no ambiente **Antigravity + Gemini + MCPs (Serena, Context7) + Turborepo + GitHub Actions**.

O **`agente-arquiteto`** é o piloto ativo que define o padrão estrutural (*Progressive Disclosure*, templates, referências sob demanda e scripts determinísticos) para a criação dos demais agentes.

---

## Catálogo de Agentes

| Agente (Skill ID) | Papel | Responsabilidade Principal | Entregáveis | Status |
| --- | --- | --- | --- | --- |
| `agente-arquiteto` | Arquiteto de Software | Interpretar requisitos e definir arquitetura | Especificação técnica, diagramas (C4 DSL + Mermaid) e ADRs | **Ativo (Piloto)** |
| `agente-orc` | Orquestrador | Coordenar o trabalho de todos os outros agentes | Planejamento, delegação, coordenação, validação e rastreabilidade | **Ativo** |
| `agente-dev-back` | Desenvolvedor Backend | Desenvolver e implementar funcionalidades backend (NestJS/Prisma/TS) | Código-fonte backend e testes unitários iniciais | Planejado |
| `agente-dev-front` | Desenvolvedor Frontend | Desenvolver e implementar frontends com React e interface | Código-fonte frontend | Planejado |
| `agente-qa` | Engenheiro de QA | Criar e executar testes de API, integração e E2E para identificar defeitos | Relatório de testes e cobertura | Planejado |
| `agente-review` | Revisor de Código | Avaliar qualidade, segurança e padrões dos códigos | Relatório de revisão e correções solicitadas | Planejado |
| `agente-doc` | Documentador | Consolidar documentação técnica publicada e documentação funcional | Documentação técnica (MkDocs Material + Mermaid) e funcional | Planejado |
| `agente-devsecops` | DevSecOps | Gerenciar contêineres, infraestrutura, CI/CD, automação, segurança e cloud | Pipelines, SAST/SCA, imagens Docker verificadas, proteção de segredos e testes de segurança | **Ativo** |

Detalhes de stack, entradas/saídas, matriz de permissões e fluxo de colaboração: [docs/agents/catalogo-agentes.md](docs/agents/catalogo-agentes.md).

---

## Estrutura de Diretórios e Propriedade

### Customizações Antigravity (`.agents/`)
- `.agents/rules/` — regras permanentes (`always_on`) curtas e objetivas.
- `.agents/skills/<agente>/` — skills **ativas** descobertas automaticamente pelo Antigravity.
- `.agents/templates/skill-blueprint/` — blueprint, template de handoff e checklist para criar novos agentes sem poluir a descoberta de skills ativas.

### Artefatos de Engenharia e Governança
- `requirements/` — requisitos de entrada (`REQ-NNN-*.md`).
- `docs/agents/` — catálogo multiagente, protocolo de handoff e estratégia de contexto/memória/RAG.
- `docs/memory/` — arquitetura de 3 níveis de memória (Nível 1: `global-memory.md` e `decisions-log.md`; Nível 3: `tasks/active/` e `tasks/archive/`).
- `docs/orchestration/` — planos, delegações, rastreabilidade e handoffs coordenados (`agente-orc`).
- `docs/architecture/` — fonte única de verdade arquitetural (`agente-arquiteto`):
  - `specifications/` — especificações técnicas
  - `adr/` — Architecture Decision Records
  - `diagrams/c4/workspace.dsl` — modelo C4 oficial único (Structurizr DSL)
  - `diagrams/exports/` — exportações Mermaid geradas pelo Structurizr (somente leitura)
  - `diagrams/sequence/`, `flows/`, `states/` — diagramas comportamentais Mermaid autorais
  - `handoff/` — handoffs de arquitetura para desenvolvimento
- `docs/qa/` — relatórios de testes, evidências e cobertura (`agente-qa`).
- `docs/review/` — relatórios de revisão e listas de correções (`agente-review`).
- `docs/security/` — relatórios de auditoria, SAST/SCA e segurança (`agente-devsecops`).
- `docs/functional/` — documentação funcional e consolidação MkDocs Material (`agente-doc`).

### Áreas de Implementação e Operação
- `apps/` e `packages/` — reservadas para o monorepo **Turborepo** (Onda 2: `agente-dev-back`, `agente-dev-front`, `agente-orc`).
- `infra/` — Docker Compose local (`infra/docker/`) e estrutura Terraform (`infra/terraform/`) (`agente-devsecops`).
- `.github/workflows/` — pipelines de governança, CI/CD e segurança (`agente-devsecops`, `agente-orc`).

---

## Regras Permanentes Inegociáveis

1. **Fronteiras de escrita:** agentes analíticos e documentais (`agente-arquiteto`, `agente-review`, `agente-doc`) **não modificam código de produção**.
2. **Sem invenção:** não inventar requisitos, contratos, integrações ou resultados de ferramentas. Marcar sempre premissas como `Premissa` ou `Em Aberto`.
3. **Validação real:** nunca declarar validação concluída sem execução real da ferramenta. Classificar cada verificação como `Validado`, `Falhou`, `Pendente` ou `Não aplicável`.
4. **Handoff estruturado:** toda passagem de trabalho entre agentes deve seguir [docs/agents/protocolo-handoff.md](docs/agents/protocolo-handoff.md).
5. **Contexto mínimo e 3 níveis de memória:** seguir [docs/agents/estrategia-contexto-memoria-rag.md](docs/agents/estrategia-contexto-memoria-rag.md) — Nível 1 (`docs/memory/global-memory.md`), Nível 2 (`.agents/skills/<agente>/references/agent-memory.md`) e Nível 3 (`docs/memory/tasks/active/`, arquivada ou descartada após conclusão).
6. **Segurança desde o início:** nenhuma credencial, token ou segredo deve ser versionado no repositório.
