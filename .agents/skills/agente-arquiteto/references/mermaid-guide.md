# Guia de Diagramas Comportamentais — Mermaid

## 1. Papel do Mermaid na Arquitetura

Use Mermaid exclusivamente para representar **comportamento e interações**:
- **Sequência (`docs/architecture/diagrams/sequence/`):** chamadas entre serviços, fluxos de APIs, autenticação, comunicação síncrona/assíncrona e integrações externas.
- **Fluxos (`docs/architecture/diagrams/flows/`):** processos de negócio, decisões, tratamento de exceções e processamento assíncrono.
- **Estados (`docs/architecture/diagrams/states/`):** ciclos de vida de entidades, pedidos e transações.

> Não crie diagramas C4 (Contexto/Containers/Componentes) manualmente em Mermaid. Modelos C4 devem ser definidos em `docs/architecture/diagrams/c4/workspace.dsl` e exportados para `docs/architecture/diagrams/exports/`.

## 2. Convenções de Nomenclatura

Letras minúsculas separadas por hífen:
- `<processo>-sequence.md` (ex.: `pedido-sequence.md`)
- `<processo>-flow.md` (ex.: `processamento-pedido-flow.md`)
- `<entidade>-state.md` (ex.: `pedido-state.md`)

## 3. Estrutura Obrigatória do Arquivo Markdown

Todo arquivo de diagrama Mermaid autoral deve conter:
1. **Título**
2. **Objetivo**
3. **Requisitos Relacionados** (IDs `RF`/`RNF` ou premissas)
4. **Diagrama** (bloco cercado com ```` ```mermaid ````)
5. **Descrição do Fluxo** (fluxo principal e fluxos alternativos/erro)
6. **Premissas e Observações Técnicas**

## 4. Regras de Qualidade e Validação

- Garantir alinhamento exato dos nomes de participantes/serviços com o `workspace.dsl` e a Especificação Técnica.
- Representar fluxos de erro relevantes (ex.: timeout, idempotência, falha de pagamento), evitando diagramas excessivamente extensos.
- **Validação:**
  - Conferir sintaxe, participantes, ordem de chamadas e cobertura de requisitos.
  - Se `mmdc` (`@mermaid-js/mermaid-cli`) estiver disponível no ambiente, executar validação sintática/renderização.
  - Caso não haja ferramenta de renderização local, classificar explicitamente a validação visual como `Pendente`.
