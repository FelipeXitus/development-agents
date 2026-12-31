# Performance e Escalabilidade (`docs/performance/`)

Este diretório é gerenciado exclusivamente pelo **`agente-performance`** (em modo somente leitura sobre código de produção, Prisma DDL e infraestrutura) e concentra budgets de desempenho, benchmarks, relatórios k6/Lighthouse/DevTools, diagnósticos de gargalos (`EXPLAIN ANALYZE` / `pg_stat_statements`) e validações antes/depois.

---

## Artefatos Gerenciados

- **[performance-budgets.json](performance-budgets.json):** budgets baseline de Core Web Vitals, latência de API e banco de dados (marcados como `baseline_premissa` até confirmação de SLA por projeto no PRD).
- **`tests/performance/`:** suítes de testes de carga k6 OSS e configurações Lighthouse CI.

## Execução Local

```powershell
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-performance/scripts/run-perf-checks.ps1" -Action all
```
