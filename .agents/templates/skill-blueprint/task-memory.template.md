# TASK-<ID>: <Título Curto da Tarefa>

- **Status:** Ativa | Arquivada
- **Criada em:** AAAA-MM-DD
- **TTL (dias):** 7
- **Agente Responsável:** `<agente>`
- **Correlation ID / Handoff:** `CORR-...` / `docs/orchestration/...`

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

## 6. Síntese de Encerramento (Preencher ao Arquivar)

- **Resultado final:** ...
- **Lições / candidatas a aprendizagem controlada:** Nenhuma (ou `LPROP-NNN`)

---

> **Ciclo de vida (Nível 3):** após concluir esta tarefa, execute `.agents/skills/agente-knowledge-rag/scripts/memory-manager.ps1 -Action archive -TaskId TASK-<ID>` (ou `-Action discard` se efêmera).
