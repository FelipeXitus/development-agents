# Relatório de Performance e Benchmark — <Escopo>

- **Data:** AAAA-MM-DD
- **Responsável:** `agente-performance` (somente leitura em código e DDL)
- **Ambiente / Dataset:** `<hardware, Compose, volume de registros>`
- **Status vs. Budgets (`performance-budgets.json`):** Aprovado | Atenção | Reprovado | Parcial (Pendente)

---

## 1. Resumo das Medições

| Camada | Ferramenta | Métrica | Budget Alvo | Baseline | Pós-Otimização | Status |
| --- | --- | --- | --- | --- | --- | --- |
| Frontend | Lighthouse / DevTools | LCP / INP / CLS | ≤ 2.5s / ≤ 200ms / ≤ 0.1 | ... | ... | ... |
| Backend API | k6 OSS | P95 / P99 / Erro % | ... | ... | ... | ... |
| Banco de Dados | `EXPLAIN` / `pg_stat_statements` | Latência média / `Seq Scan` | ... | ... | ... | ... |
| Recursos | Prometheus / Grafana | CPU / Heap RAM / Pool | ... | ... | ... | ... |

## 2. Gargalos Identificados e Recomendações (`ADVISORY`)

| ID | Severidade | Camada | Evidência | Recomendação | Agente Destino |
| --- | --- | --- | --- | --- | --- |
| PERF-01 | — | — | — | — | — |

## 3. Limitações de Medição e Pendências

- ...
