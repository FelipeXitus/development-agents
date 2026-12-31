# PLAN-<ID>: <Título da Entrega ou Iniciativa>

- **Data:** AAAA-MM-DD
- **Responsável:** `agente-orc`
- **Status:** Planejamento | Em Execução | Bloqueado | Concluído
- **Requisitos de Origem:** `requirements/REQ-NNN-<slug>.md`
- **Matriz de Rastreabilidade:** `docs/orchestration/TRACE-<ID>-<slug>.md`

---

## 1. Objetivo e Critérios de Sucesso

Descreva o objetivo consolidado da entrega e os critérios globais de aceite.

## 2. Agentes Envolvidos e Prontidão

| Agente | Papel nesta Entrega | Status da Skill (`Ativo` / `Planejado`) | Pré-requisitos |
| --- | --- | --- | --- |
| `agente-arquiteto` | ... | Ativo | ... |

## 3. Plano de Delegação e Dependências

| Tarefa | Agente Destino | Depende de | Handoff | Gate de Saída | Status |
| --- | --- | --- | --- | --- | --- |
| T-01 | `agente-arquiteto` | — | `HANDOFF-...` | `structurizr.ps1 -Action validate` | Pendente |
| T-02 | `agente-devsecops` | T-01 | `HANDOFF-...` | `devsecops-check.ps1 -Action all` | Pendente |

## 4. Gates Consolidados

| Gate | Ferramenta / Workflow | Resultado (`Validado` / `Falhou` / `Pendente` / `Não aplicável`) | Evidência |
| --- | --- | --- | --- |
| Orquestração e links | `check-orchestration.ps1` | Pendente | — |
| Arquitetura C4 | `structurizr.ps1` | Pendente | — |
| Segurança e CI | `devsecops-check.ps1` | Pendente | — |

## 5. Riscos, Bloqueios e Decisões Pendentes

- ...
