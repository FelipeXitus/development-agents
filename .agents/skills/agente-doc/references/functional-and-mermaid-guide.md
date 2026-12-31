# Guia de Documentação Funcional e Diagramas Mermaid (`agente-doc`)

## 1. Separação Entre Documentação Técnica e Funcional

| Dimensão | Documentação Técnica Publicada | Documentação Funcional (`docs/functional/`) |
| --- | --- | --- |
| **Público-alvo** | Desenvolvedores, arquitetos, QA e DevSecOps | Produto, negócio, operações, suporte e usuários-chave |
| **Foco** | Arquitetura (links C4/ADRs), setup local, contratos de API, segurança, observabilidade e operação | Objetivos de negócio, perfis de acesso, jornadas ponta a ponta, regras de negócio, estados e erros visíveis |
| **Linguagem** | Precisa, técnica e rastreável a código/contratos | Clara, direta e orientada a valor/comportamento sem jargão de implementação desnecessário |

## 2. Boas Práticas de Diagramas Mermaid no Portal

- Utilizar Mermaid para **fluxos de jornada (`flowchart`)**, **interações (`sequenceDiagram`)** e **ciclos de vida (`stateDiagram-v2`)**.
- Não recriar diagramas C4 manualmente em Mermaid; referenciar os artefatos oficiais mantidos pelo `agente-arquiteto` em `docs/architecture/diagrams/c4/workspace.dsl` / `exports/`.
- Colocar rótulos entre aspas quando contiverem parênteses, colchetes ou pontuação especial (ex.: `A["Criar Pedido (POST)"]`) para evitar erros de renderização no MkDocs Material.
- Manter diagramas legíveis (idealmente até 10–15 nós por diagrama; dividir jornadas complexas em subfluxos).
