# Protocolo Formal de Comunicação Entre Agentes

Este protocolo define o contrato estruturado de troca de mensagens entre todos os agentes da plataforma `development-agents`, complementando as regras de transição e gates de [protocolo-handoff.md](protocolo-handoff.md).

---

## 1. Taxonomia Oficial de Mensagens (5 Tipos)

| Tipo | Quem Emite | Finalidade | Exemplo |
| --- | --- | --- | --- |
| **`DELEGATION`** | `agente-orc` | Atribuir tarefa com escopo mínimo, Memória Nível 3 e critérios de aceite | `agente-orc` → `agente-database` |
| **`HANDOFF`** | Qualquer especialista | Entregar artefatos validados para a etapa seguinte | `agente-database` → `agente-dev-back` |
| **`REJECTION`** | `agente-qa`, `agente-review`, `agente-devsecops`, `agente-governance` | Devolver entrega com defeitos/bloqueios priorizados e evidência real | `agente-review` → `agente-orc` |
| **`ADVISORY`** | `agente-tech-health`, `agente-performance`, `agente-knowledge-rag`, `agente-arquiteto` | Emitir recomendação preventiva, alerta de CVE/EOL, gargalo ou otimização sem editar código alheio | `agente-tech-health` → `agente-po` |
| **`ESCALATION`** | `agente-orc`, `agente-governance` ou qualquer agente bloqueado | Solicitar decisão humana explícita (ADR crítico, conflito, regra global ou limite de retrabalho atingido) | `agente-orc` → `human` |

---

## 2. Envelope Estruturado Obrigatório (YAML Frontmatter)

Toda mensagem/handoff persistida em `docs/orchestration/handoffs/` ou `docs/architecture/handoff/` deve iniciar com frontmatter YAML aderente a [.agents/schemas/agent-message.schema.json](../../.agents/schemas/agent-message.schema.json):

```yaml
---
message_id: MSG-20261231-001
correlation_id: CORR-PRD001-US001
type: HANDOFF
from: agente-database
to: agente-dev-back
priority: high
status: ready
task_memory_ref: docs/memory/tasks/active/TASK-001-pedidos-schema.md
artifacts_in:
  - docs/architecture/adr/ADR-002-persistencia-postgresql-e-migracoes-flyway.md
artifacts_out:
  - docs/database/DER-pedidos.md
  - apps/api/prisma/schema.prisma
validation_status: validated
rework_cycle: 0
created_at: 2026-12-31T10:00:00-03:00
---
```

---

## 3. Regras e Guardrails de Comunicação

1. **Rastreabilidade por `correlation_id`:** todas as mensagens da mesma história/demanda compartilham o mesmo `correlation_id` do início (`agente-po`) até a release (`agente-governance` / `agente-doc`).
2. **Regra Anti-Loop Infinito:** o campo `rework_cycle` é incrementado a cada `REJECTION`. Ao atingir **`rework_cycle >= 2`** no mesmo par/escopo, o `agente-orc` deve interromper o ciclo e emitir **`ESCALATION`** para decisão humana.
3. **Contexto Mínimo no Payload:** é proibido colar histórico bruto de conversa, logs extensos ou arquivos inteiros no corpo da mensagem — referenciar sempre `task_memory_ref` e caminhos/linhas exatos em `artifacts_in` / `artifacts_out`.
4. **Honestidade de `validation_status`:** valores permitidos: `validated`, `failed`, `pending`, `not_applicable`. Um `HANDOFF` com `validation_status: failed` é inválido e deve ser corrigido ou convertido em `ESCALATION`.

---

## 4. Validação Determinística

```powershell
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-orc/scripts/validate-messages.ps1"
```
