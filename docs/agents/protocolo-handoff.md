# Protocolo de Handoff Entre Agentes

Este protocolo padroniza a passagem de trabalho entre os **12 agentes** do repositório, garantindo dono único por artefato, contexto mínimo, rastreabilidade e gates explícitos de qualidade.

---

## 1. Princípios

1. **Autossuficiência com Contexto Mínimo:** o agente receptor deve executar sua etapa lendo o handoff, sua Memória Nível 2 e a Memória de Tarefa (Nível 3) contendo apenas os arquivos e trechos relevantes — sem histórico bruto.
2. **Rastreabilidade:** todo handoff referencia IDs (`PRD-NNN`, `US-NNN`, `RF-NN`, `RNF-NN`, `ADR-NNN`) e artefatos de entrada/saída.
3. **Gate Explícito:** nenhum agente inicia implementação ou aprova entrega com bloqueios críticos não resolvidos.
4. **Honestidade de Status:** toda validação registrada no handoff indica `Validado`, `Falhou`, `Pendente` ou `Não aplicável`.

---

## 2. Convenção de Arquivos e Localização

- **Handoffs coordenados pelo fluxo geral:** `docs/orchestration/handoffs/HANDOFF-<origem>-para-<destino>-<id>.md`
- **Handoffs específicos de arquitetura:** `docs/architecture/handoff/HANDOFF-arquiteto-para-<destino>-<id>.md`
- **Template padrão (com envelope YAML obrigatório):** [.agents/templates/skill-blueprint/handoff-template.md](../../.agents/templates/skill-blueprint/handoff-template.md)
- **Protocolo formal de comunicação e schema JSON:** [protocolo-comunicacao.md](protocolo-comunicacao.md) e [.agents/schemas/agent-message.schema.json](../../.agents/schemas/agent-message.schema.json)

### Estados Permitidos
- `Rascunho` — em elaboração pelo agente de origem.
- `Pronto para Execução` — critérios de entrada atendidos; liberado para o agente receptor.
- `Em Execução` — assumido pelo agente receptor.
- `Bloqueado` — depende de decisão humana, requisito ausente ou correção em etapa anterior.
- `Concluído` — entregáveis produzidos e verificados conforme critérios de aceite.
- `Reprovado` — devolvido por `agente-review`, `agente-qa` ou `agente-devsecops` com correções obrigatórias.

---

## 3. Contratos de Transição (Matriz de Gates — 12 Agentes)

| Transição | Artefatos Obrigatórios de Entrada | Critério de Liberação (Gate) |
| --- | --- | --- |
| `negócio` → `agente-po` | Briefing / necessidade de negócio | Escopo inicial compreendido; lacunas marcadas como `Premissa` ou `Em Aberto` |
| `agente-po` → `agente-orc` / `agente-arquiteto` / `agente-ux-ui` | `requirements/PRD-*.md`, histórias `US-*.md`, regras de negócio, critérios de aceite e backlog priorizado | `validate-requirements.ps1` aprovado (`0`); critérios de aceite testáveis e prioridades definidas |
| `agente-arquiteto` → `agente-database` | Spec técnica, ADRs de persistência e fronteiras de dados entre módulos | `structurizr.ps1 -Action validate` aprovado (`0`); decisões macro de persistência registradas |
| `agente-database` → `agente-dev-back` | DER (`docs/database/`), `apps/api/prisma/schema.prisma`, migrations e índices validados | `prisma validate` / checks de banco aprovados; contrato de entidades e constraints estável |
| `agente-ux-ui` → `agente-dev-front` | Wireframes/fluxos (`docs/design/`), tokens e componentes em `packages/ui/` (WCAG) | Design System compilável, diretrizes WCAG definidas e estados (`loading`/`empty`/`error`) especificados |
| `agente-orc` → `agente-dev-back` / `agente-dev-front` | Plano, Memória de Tarefa (Nível 3), contratos OpenAPI/GraphQL (`packages/contracts/`) | Contratos definidos, schema Prisma / `packages/ui/` prontos e critérios de aceite explícitos |
| `agente-dev-*` / `agente-database` / `agente-ux-ui` → `agente-qa` e `agente-review` | Código implementado, build/lint limpos e testes unitários iniciais | Build sem erros, lint aprovado e escopo rastreável à tarefa |
| `agente-qa` / `agente-review` → `agente-orc` | Relatórios em `docs/qa/` e `docs/review/` | Sem defeitos críticos/bloqueantes abertos (ou devolvido como `Reprovado` com correções priorizadas) |
| `agente-arquiteto` + `agente-database` + `agente-knowledge-rag` → `agente-devsecops` | Requisitos de runtime, extensões (`pgvector`), portas, variáveis (`.env.example`) e políticas de backup | Sem segredos hardcoded e requisitos operacionais/segurança explicitados |
| `todos` → `agente-doc` | Spec técnica, ADRs, contratos estáveis, evidências de QA e código entregue | Funcionalidades validadas para consolidação no portal MkDocs Material (`docs/functional/`) |
| `todos` ↔ `agente-knowledge-rag` | Decisões validadas, novos ADRs/specs e encerramento de tarefas | Memória Nível 1/3 atualizada, índice RAG sincronizado e tarefas concluídas arquivadas/descartadas |
