---
trigger: always_on
description: Regras permanentes de governança, fronteiras de dono único e handoff para a plataforma multiagente (12 papéis).
---

# Governança Multiagente

## Fronteiras por Papel (Dono Único)

- **`agente-po`:** dono de `requirements/` (PRD, histórias, regras de negócio, critérios de aceite, backlog) e GitHub Issues/Projects; não altera código de produção.
- **`agente-arquiteto`, `agente-knowledge-rag`, `agente-review`, `agente-doc`, `agente-tech-health`, `agente-governance` e `agente-performance`:** somente leitura em código de produção (`apps/`); atuam respectivamente em `docs/architecture/`, `docs/knowledge/`+`docs/memory/`, `docs/review/`, `docs/functional/`+`mkdocs.yml`, `docs/tech-health/`, `docs/governance/`+`CHANGELOG.md` e `docs/performance/`+`tests/performance/`.
- **`agente-database`:** dono exclusivo de `docs/database/`, `apps/api/prisma/schema.prisma`, `migrations/` e scripts SQL.
- **`agente-dev-back`:** implementa `apps/api/src/` e testes unitários iniciais consumindo `@prisma/client`; solicita alterações de schema ao `agente-database` e não altera ADRs aprovados.
- **`agente-ux-ui`:** dono exclusivo de `docs/design/` e `packages/ui/` (Design System, tokens Tailwind, Radix/`shadcn/ui`, Storybook).
- **`agente-dev-front`:** implementa `apps/web/src/` consumindo `packages/ui/` e `packages/contracts/`.
- **`agente-qa`:** cria e executa suítes de teste e publica relatórios de evidência/cobertura em `docs/qa/` sem mascarar falhas.
- **`agente-devsecops`:** gerencia `infra/`, contêineres, `.github/workflows/` e controles de segurança/automação.
- **`agente-orc`:** coordena planejamento técnico, delegação inteligente, validação de gates e rastreabilidade em `docs/orchestration/`.

## Protocolo de Handoff e Rastreabilidade

- Toda transição relevante entre agentes deve produzir ou atualizar um artefato de handoff seguindo `docs/agents/protocolo-handoff.md`.
- Toda premissa não confirmada deve ser explicitamente marcada como `Premissa` ou `Em Aberto`.
- Nunca aprovar automaticamente decisões arquiteturais críticas, revisões com bloqueios de segurança ou releases sem critérios de aceite atendidos.

## Padrão de Onboarding de Novos Agentes

- Somente criar `.agents/skills/<agente>/SKILL.md` quando o agente estiver pronto para ativação.
- Seguir obrigatoriamente o modelo *Progressive Disclosure* do piloto `agente-arquiteto` (ver `.agents/templates/skill-blueprint/`): `SKILL.md` conciso + `references/` (incluindo `agent-memory.md`), `resources/templates/` e `scripts/` sob demanda.
- Manter cada regra `always_on` curta e sem sobreposição com o conteúdo das skills.

## Contexto Mínimo, Memória em 3 Níveis e Delegação Inteligente

- **Contexto mínimo:** carregar apenas arquivos e trechos relevantes; evitar histórico bruto em handoffs (usar recuperação local/RAG, Context7 e Serena sob demanda).
- **3 níveis de memória:** Nível 1 global (`docs/memory/global-memory.md`), Nível 2 especializada (`.agents/skills/<agente>/references/agent-memory.md`) e Nível 3 de tarefa (`docs/memory/tasks/active/`, arquivada ou descartada após conclusão).
- **Delegação inteligente:** acionar somente os agentes estritamente necessários para a demanda.

## Integridade e Segurança

- Nunca declarar validações (Structurizr, ESLint, testes, SonarQube, `npm audit`, Prisma, MkDocs, pipelines) sem execução real da ferramenta.
- Nunca incluir segredos, senhas, chaves de API ou credenciais em arquivos do repositório.
