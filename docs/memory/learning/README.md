# Aprendizagem Contínua Controlada (`docs/memory/learning/`)

Este subsistema permite que a plataforma evolua regras e memórias especializadas a partir de evidências reais de execução, **proibindo auto-modificação cega de regras** por meio de **4 Guardrails Obrigatórios**.

---

## Os 4 Guardrails Inegociáveis

Toda proposta de nova regra (`LPROP-NNN-*.md` baseada em [learning-proposal.template.md](../../../.agents/templates/skill-blueprint/learning-proposal.template.md)) só pode ser promovida se satisfizer **todos** os 4 guardrails validados por [validate-learning-proposal.ps1](../../../.agents/skills/agente-knowledge-rag/scripts/validate-learning-proposal.ps1):

1. **Guardrail 1 — Evidência de Funcionamento da Solução:**
   - Exige `evidence_refs` não vazio apontando para arquivos/evidências reais existentes no repositório (relatório de QA, Review, Performance, Quality Gates ou PR/diff validado). Hipóteses teóricas são rejeitadas.
2. **Guardrail 2 — Validação Técnica:**
   - Exige `quality_gates_passed: true` e revisão técnica formal registrada (`technical_reviewer`: `agente-review`, `agente-arquiteto` ou `agente-governance`) confirmando que a regra é generalizável e não um *workaround* pontual.
3. **Guardrail 3 — Ausência de Conflito:**
   - Exige `conflict_check_status: no_conflict` e verificação cruzada contra `.agents/rules/`, `docs/architecture/adr/`, dono único dos agentes e orçamento de tokens (`token-budget-report.ps1 -Strict`).
4. **Guardrail 4 — Aprovação Explícita para Regras Globais:**
   - Para `target_scope: global_rule` ou `level1_memory` (qualquer alteração em `AGENTS.md`, `.agents/rules/*.md` ou `docs/memory/global-memory.md`), **é obrigatória aprovação humana explícita registrada** (`human_approval_status: approved`, `approved_by` e `approved_at`).
   - Alterações locais em `level2_agent_memory` podem ser promovidas após os Guardrails 1, 2 e 3 + revisão técnica.

---

## Fluxo e Diretórios

- `proposals/` — propostas `LPROP-NNN-*.md` em validação.
- `approved/` — regras promovidas (com ID `LR-NNN` e rastro de rollback).
- `rejected/` — propostas rejeitadas (evita rediscutir regras inválidas).
- [learning-log.md](learning-log.md) — histórico auditável de promoções e rejeições.

```powershell
# Validar todas as propostas pendentes contra os 4 guardrails
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-knowledge-rag/scripts/validate-learning-proposal.ps1"
```
