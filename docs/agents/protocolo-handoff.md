# Protocolo de Handoff Entre Agentes

Este protocolo padroniza a passagem de trabalho entre os agentes do repositório, garantindo rastreabilidade, autonomia de contexto e gates explícitos de qualidade.

---

## 1. Princípios

1. **Autossuficiência:** o agente receptor deve conseguir executar sua etapa lendo o handoff e os artefatos referenciados, sem depender do histórico da conversa anterior.
2. **Rastreabilidade:** todo handoff referencia IDs de requisitos (`REQ-NNN` / `RF-NN` / `RNF-NN`), ADRs e artefatos de entrada/saída.
3. **Gate Explícito:** nenhum agente deve iniciar implementação ou aprovar uma entrega quando houver bloqueios críticos não resolvidos.
4. **Honestidade de Status:** toda validação registrada no handoff deve indicar `Validado`, `Falhou`, `Pendente` ou `Não aplicável`.

---

## 2. Convenção de Arquivos e Localização

- **Handoffs coordenados pelo fluxo geral:** `docs/orchestration/handoffs/HANDOFF-<origem>-para-<destino>-<id>.md`
- **Handoffs específicos de arquitetura para desenvolvimento:** `docs/architecture/handoff/HANDOFF-arquiteto-para-<destino>-<id>.md`
- **Template padrão:** [.agents/templates/skill-blueprint/handoff-template.md](../../.agents/templates/skill-blueprint/handoff-template.md)

### Estados Permitidos
- `Rascunho` — em elaboração pelo agente de origem.
- `Pronto para Execução` — critérios de entrada atendidos; liberado para o agente receptor.
- `Em Execução` — assumido pelo agente receptor.
- `Bloqueado` — depende de decisão humana, requisito ausente ou correção em etapa anterior.
- `Concluído` — entregáveis produzidos e verificados conforme critérios de aceite.
- `Reprovado` — devolvido por `agente-review`, `agente-qa` ou `agente-devsecops` com correções obrigatórias.

---

## 3. Contratos de Transição (Matriz de Gates)

| Transição | Artefatos Obrigatórios de Entrada | Critério de Liberação (Gate) |
| --- | --- | --- |
| `requisitos` → `agente-arquiteto` | `requirements/REQ-*.md` (ou briefing validado) | Objetivos e escopo mínimos identificados; itens ausentes marcados como `Premissa` ou `Em Aberto` |
| `agente-arquiteto` → `agente-orc` / `agente-dev-*` | Spec técnica, `workspace.dsl` validado, diagramas Mermaid e ADRs | `structurizr.ps1 -Action validate` aprovado (`0`); ADRs críticos revisados/aprovados ou riscos assumidos explicitamente |
| `agente-orc` → `agente-dev-back` / `agente-dev-front` | Plano de tarefas, escopo de módulo/feature e contratos de API | Contratos REST/OpenAPI ou GraphQL definidos; critérios de aceite explícitos |
| `agente-dev-*` → `agente-qa` | Código implementado, build passando e testes unitários iniciais | Build sem erros, lint limpo e instruções de execução local/ambiente disponíveis |
| `agente-dev-*` → `agente-review` | Diff/branch implementada, lint local e referência à Spec/ADRs | Código compila, formatação/ESLint verificados e escopo rastreável à tarefa |
| `agente-qa` / `agente-review` → `agente-orc` | Relatórios em `docs/qa/` e `docs/review/` | Sem defeitos críticos/bloqueantes abertos (ou devolvido como `Reprovado` com plano de correção) |
| `agente-dev-*` + `agente-arquiteto` → `agente-devsecops` | Requisitos de runtime, variáveis de ambiente (sem valores secretos) e portas/dependências | Manifestos de build íntegros e requisitos de segurança/observabilidade documentados |
| `todos` → `agente-doc` | Spec técnica, ADRs, contratos de API, evidências de QA e código estável | Funcionalidades validadas e contratos de API estabilizados para publicação em MkDocs Material |
