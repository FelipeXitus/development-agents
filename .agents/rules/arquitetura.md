---
trigger: always_on
description: Regras permanentes de governança arquitetural do repositório.
---

# Regras Permanentes de Arquitetura

## Princípios

- Priorizar simplicidade e evitar complexidade acidental.
- Aplicar separação clara de responsabilidades, alta coesão e baixo acoplamento.
- Considerar segurança (*Security by Design*) e observabilidade desde a concepção.
- Projetar para manutenção, testabilidade e evolução incremental.

## Decisões Arquiteturais (ADRs)

Toda decisão arquitetural significativa deve possuir um ADR em `docs/architecture/adr/` contendo:
1. Contexto e requisitos relacionados.
2. Alternativas consideradas (vantagens e desvantagens).
3. Decisão e justificativa técnica fundamentada.
4. Consequências e riscos conhecidos.
5. Status explícito (`Proposto`, `Aceito`, `Rejeitado` ou `Substituído`) — nunca aprovar decisões críticas automaticamente.

## Fonte Única de Verdade de Diagramas

- **Structurizr DSL** (`docs/architecture/diagrams/c4/workspace.dsl`) é a fonte oficial exclusiva para modelos C4 (C1, C2 e C3).
- **Mermaid** representa apenas comportamento (sequência, fluxos e estados) ou exportações geradas automaticamente em `docs/architecture/diagrams/exports/`.
- Não manter modelos C4 duplicados em múltiplos arquivos `.dsl` ou em Mermaid manual.

## Restrições de Qualidade

- Não modificar código de produção em tarefas de arquitetura.
- Não inventar requisitos, integrações ou resultados de ferramentas/MCPs.
- Reportar claramente limitações, indisponibilidades de ferramentas e pendências abertas.
- Validar artefatos com ferramentas locais antes de concluir (classificando cada item como `Validado`, `Falhou`, `Pendente` ou `Não aplicável`).
