# AGENTS.md — Governança do Workspace de Arquitetura

Este repositório centraliza definições, especificações, diagramas e decisões arquiteturais assistidas por agentes no ambiente **Antigravity + Gemini + Serena + Context7 + Mermaid + Structurizr DSL**.

## Escopo e Restrições Permanentes

- **Não modificar código de produção** durante atividades de definição, revisão ou documentação arquitetural.
- **Não inventar requisitos, componentes ou resultados de validação.** Toda premissa assumida deve ser marcada explicitamente como `Premissa` ou `Em Aberto`.
- **Nunca declarar validação concluída sem execução real da ferramenta** (ex.: Structurizr CLI). Se indisponível, registrar explicitamente como `Pendente`.

## Fonte Única de Verdade (SSOT)

- **Modelo C4 oficial:** `docs/architecture/diagrams/c4/workspace.dsl`
- **Exportações Mermaid geradas pelo Structurizr:** `docs/architecture/diagrams/exports/` (somente leitura; nunca editar manualmente como substituto do DSL)
- **Diagramas comportamentais Mermaid (autorais):**
  - Sequência: `docs/architecture/diagrams/sequence/`
  - Fluxos: `docs/architecture/diagrams/flows/`
  - Estados: `docs/architecture/diagrams/states/`
- **Especificações técnicas:** `docs/architecture/specifications/`
- **Registros de Decisão Arquitetural (ADRs):** `docs/architecture/adr/`
- **Requisitos de entrada:** `requirements/`

## Customizações do Antigravity

- **Regras permanentes:** `.agents/rules/`
- **Skills sob demanda:** `.agents/skills/`
  - `agente-arquiteto`: interpretar requisitos, definir arquitetura e produzir Especificação Técnica, Diagramas (Structurizr DSL + Mermaid) e ADRs.
