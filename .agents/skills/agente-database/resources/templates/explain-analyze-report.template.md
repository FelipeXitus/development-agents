# Relatório de Tuning SQL (`EXPLAIN ANALYZE`) — <Escopo>

- **Data:** AAAA-MM-DD
- **Responsável:** `agente-database`
- **Ambiente de Medição:** PostgreSQL 16 (Local Docker / Staging) — volume de linhas: `<N>`

---

## 1. Consulta Analisada

```sql
-- Inserir consulta SQL parametrizada
```

## 2. Baseline (Antes da Otimização)

- **Tempo de execução:** `... ms`
- **Buffers (shared hit / read):** `...`
- **Gargalo identificado:** ex.: `Seq Scan` em tabela X / estimativa incorreta / sort em disco.

## 3. Alteração Aplicada (Índice / Reescrita)

- Migration / SQL aplicado: `...`

## 4. Resultado (Depois da Otimização)

- **Tempo de execução:** `... ms` (redução de `...%`)
- **Plano obtido:** ex.: `Index Scan using idx_...`
- **Impacto em escrita e armazenamento:** ...
