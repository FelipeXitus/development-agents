---
proposal_id: LPROP-001
rule_id: LR-001
title: "<Título objetivo da regra ou aprendizado>"
proposed_by: agente-review
target_scope: level2_agent_memory # level2_agent_memory | level1_memory | global_rule
target_file: .agents/skills/agente-dev-back/references/agent-memory.md
evidence_refs:
  - docs/governance/quality-gates-report.json
quality_gates_passed: false
technical_reviewer: ""
conflict_check_status: pending # pending | no_conflict | conflict_found
human_approval_status: pending # not_required (somente level2) | pending | approved | rejected
approved_by: ""
approved_at: ""
created_at: AAAA-MM-DD
---

# LPROP-NNN: <Título da Proposta de Aprendizagem>

## 1. Problema Observado e Causa Raiz

Descreva o incidente, defeito ou retrabalho recorrente que motivou esta proposta.

## 2. Solução Comprovada (Guardrail 1 — Evidência)

Explique o que foi aplicado e como a evidência listada em `evidence_refs` comprova o funcionamento real da solução.

## 3. Texto Exato da Regra Proposta

> Escreva a regra em formato conciso (1–3 linhas) preservando o orçamento de tokens.

## 4. Análise de Validação Técnica e Conflitos (Guardrails 2 e 3)

- **Generalização:** por que esta regra não é um *workaround* pontual?
- **Checagem contra ADRs, dono único e regras existentes:** ...
- **Impacto estimado em tokens:** `~N` tokens.

## 5. Plano de Rollback

Como reverter esta regra caso cause regressão no scorecard de avaliação (`evaluate-agent.ps1`).
