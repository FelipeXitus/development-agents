# Modelo de Dados e DER — <Domínio ou Sistema>

- **Data:** AAAA-MM-DD
- **Responsável:** `agente-database`
- **Status:** Proposto | Validado | Em Produção
- **ADRs / Requisitos Relacionados:** `PRD-NNN`, `ADR-NNN`
- **Schema Prisma:** `apps/api/prisma/schema.prisma`

---

## 1. Diagrama Entidade-Relacionamento (DER — Mermaid)

```mermaid
erDiagram
    ENTIDADE_A ||--o{ ENTIDADE_B : "possui"
    ENTIDADE_A {
        uuid id PK
        timestamptz created_at
    }
    ENTIDADE_B {
        uuid id PK
        uuid entidade_a_id FK
        timestamptz created_at
    }
```

## 2. Dicionário de Dados e Constraints

| Tabela | Coluna | Tipo PostgreSQL | Nulável | Constraint / Default | Descrição |
| --- | --- | --- | --- | --- | --- |
| ... | ... | ... | Não | `PK` / `UNIQUE` / `FK` | ... |

## 3. Índices Planejados

| Índice | Tabela | Colunas / Expressão | Tipo | Consulta Atendida |
| --- | --- | --- | --- | --- |
| `idx_...` | ... | `(...)` | B-Tree / Parcial / GIN / HNSW | ... |

## 4. Segurança, Privacidade (LGPD) e Retenção

- **Dados sensíveis / PII:** ...
- **Política de retenção / arquivamento:** ...
- **Premissas / Pendências:** ...
