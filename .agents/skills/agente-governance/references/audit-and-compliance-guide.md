# Guia de Auditoria, Rastreabilidade e Guardrails de Aprendizagem

## 1. Cadeia de Rastreabilidade Auditável

O `agente-governance` verifica a integridade da cadeia ponta a ponta sem lacunas silenciosas:

```text
PRD/US (requirements/)
  └─> ADR / Spec / C4 (docs/architecture/)
        └─> DER / Prisma (docs/database/, apps/api/prisma/) & Design (docs/design/, packages/ui/)
              └─> Implementação (apps/api/src/, apps/web/src/) & Commits (Conventional Commits)
                    └─> Evidências (docs/qa/, docs/review/, docs/tech-health/, docs/performance/)
                          └─> Documentação Publicada (docs/functional/, mkdocs.yml) & Release (CHANGELOG.md)
```

## 2. Auditoria de Conformidade Documental e Arquitetural

- Verificar se novos endpoints/alterações em contratos OpenAPI/Swagger refletem na Spec e na documentação publicada (`agente-doc`).
- Verificar se decisões estruturais relevantes possuem ADR correspondente e se nenhum ADR crítico em status `Proposto` foi promovido a produção sem aprovação explícita.
- Verificar se `docs/governance/quality-gates-report.json` e `docs/evals/scorecards/EVAL-baseline.json` estão atualizados e sem violações de tolerância zero.

## 3. Papel nos 4 Guardrails de Aprendizagem Contínua

O `agente-governance` atua como revisor de conformidade das propostas em `docs/memory/learning/proposals/LPROP-*.md`, garantindo execução de `validate-learning-proposal.ps1` e bloqueando qualquer promoção de regra global sem aprovação humana formal (`Guardrail 4`).
