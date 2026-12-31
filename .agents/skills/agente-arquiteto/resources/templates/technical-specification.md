# Especificação Técnica de Arquitetura — <Nome do Sistema>

- **Status:** Proposta Inicial (Draft) | Em Revisão | Aprovado
- **Data:** AAAA-MM-DD
- **Autor:** Agente Arquiteto
- **Stack Principal:** <Tecnologias centrais>
- **Requisitos Relacionados:** `requirements/REQ-NNN-<nome>.md` (ou informar ausência)

---

## 1. Contexto e Análise do Estado Atual

### 1.1 Inspeção do Repositório (Serena)
- **Cenário:** Greenfield (sem código de produção) | Brownfield (código existente analisado)
- **Evidências e restrições identificadas:** ...

### 1.2 Referências Técnicas Validadas (Context7)

| Tecnologia | Versão / Escopo | Fonte (Context7 ID) | Pontos Validados |
| --- | --- | --- | --- |
| ... | ... | ... | ... |

---

## 2. Escopo, Requisitos e Premissas

### 2.1 Objetivos de Negócio
- ...

### 2.2 Requisitos Funcionais (RF)
Indicar explicitamente o status (`Confirmado`, `Premissa` ou `Em Aberto`).
- **RF-01 (`Status`):** ...

### 2.3 Requisitos Não Funcionais (RNF) e Questões em Aberto

| Categoria | Requisito / Questão em Aberto | Status | Impacto Arquitetural |
| --- | --- | --- | --- |
| Volume e Carga | ... | Em Aberto | ... |
| Latência | ... | Em Aberto | ... |
| Disponibilidade / DR | ... | Em Aberto | ... |
| Segurança / Compliance | ... | Em Aberto | ... |

---

## 3. Estilo Arquitetural e Alternativas Avaliadas

Resumir a comparação de alternativas e apontar para o ADR principal.

---

## 4. Arquitetura Proposta

### 4.1 Visão Lógica, Containers e Componentes
Descrever responsabilidades e fronteiras (alinhado ao `docs/architecture/diagrams/c4/workspace.dsl`).

### 4.2 Interfaces e Contratos de API
- Estilo, versionamento, validação, tratamento de erros, paginação e idempotência.

### 4.3 Persistência e Estratégia de Dados
- Banco de dados, propriedade de dados/schemas, migrações, concorrência e consistência.

### 4.4 Integrações Externas
- Protocolos, resiliência (timeouts, retries, isolamento transacional) e contratos.

### 4.5 Segurança (*Security by Design*)
- Autenticação, autorização, transporte (TLS), proteção de dados sensíveis e gestão de segredos.

### 4.6 Observabilidade e Operação
- Logs estruturados, métricas, tracing distribuído, health probes e *graceful shutdown*.

### 4.7 Escalabilidade e Evolução
- Estratégia inicial e caminho incremental de evolução.

---

## 5. Matriz de Rastreabilidade

| Requisito / Premissa | Container / Componente (C4) | ADR Relacionado | Diagrama Comportamental |
| --- | --- | --- | --- |
| RF-01 | ... | ADR-001 | `sequence/...` |

---

## 6. Riscos Técnicos e Pendências

### 6.1 Riscos

| ID | Risco | Probabilidade | Impacto | Mitigação |
| --- | --- | --- | --- | --- |
| R-01 | ... | Média | Alto | ... |

### 6.2 Pendências Bloqueantes antes da Implementação
- ...

---

## 7. Artefatos Relacionados

- **Modelo C4 (Structurizr DSL):** [workspace.dsl](../diagrams/c4/workspace.dsl)
- **Exportações C4 (Mermaid):** `docs/architecture/diagrams/exports/`
- **Diagramas Comportamentais (Mermaid):** ...
- **ADRs:** ...
