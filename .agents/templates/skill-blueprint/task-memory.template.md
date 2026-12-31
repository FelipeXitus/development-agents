# TASK-<ID>: <Título Curto da Tarefa>

- **Status:** Ativa | Arquivada
- **Criada em:** AAAA-MM-DD
- **Agente Responsável:** `<agente>`
- **Plano / Handoff Associado:** `docs/orchestration/...`

---

## 1. Objetivo

Descreva em 1–3 frases o resultado exato esperado desta tarefa.

## 2. Arquivos Relevantes (Contexto Mínimo)

Liste **apenas** os arquivos que precisam ser lidos ou alterados:
- `caminho/do/arquivo-1` — motivo
- `caminho/do/arquivo-2` — motivo

## 3. Dependências

- Pré-requisitos técnicos, contratos, ADRs ou tarefas anteriores que bloqueiam ou alimentam esta tarefa.

## 4. Critérios de Aceite

- [ ] Critério verificável 1
- [ ] Critério verificável 2

## 5. Resumo das Decisões Anteriores

- Síntese curta (máx. 5 bullets) das decisões já tomadas que restringem esta tarefa, evitando reler históricos completos.

---

> **Ciclo de vida (Nível 3):** após concluir esta tarefa, execute `memory-manager.ps1 -Action archive -TaskId TASK-<ID>` (ou `-Action discard` se efêmera) para manter o contexto ativo limpo.
