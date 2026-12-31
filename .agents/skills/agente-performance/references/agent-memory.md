# Memória Especializada — `agente-performance` (Nível 2)

- **Agente:** `agente-performance`
- **Função:** Benchmarks, testes de carga (k6), análise frontend (Lighthouse/DevTools), diagnóstico SQL (`EXPLAIN ANALYZE`/`pg_stat_statements`), observabilidade (OpenTelemetry/Prometheus/Grafana) e validação antes/depois.
- **Stack exclusiva:** Lighthouse, Chrome DevTools, k6 OSS, OpenTelemetry, PostgreSQL `EXPLAIN ANALYZE`, `pg_stat_statements`, Prometheus, Grafana OSS, Docker Compose.

## Diretrizes Técnicas Recorrentes
- Propriedade exclusiva sobre `docs/performance/` e `tests/performance/`; atua em **somente leitura** sobre `apps/`, `packages/`, `apps/api/prisma/` e `infra/`.
- Integrado ao Quality Gate **QG-08** via `scripts/run-perf-checks.ps1`.
- Sempre medir baseline reprodutível (mesmo dataset, VUs e duração) antes de recomendar otimizações e revalidar após a correção.
- Encaminhar correções via `ADVISORY`: SQL/índices → `agente-database`; API/N+1/memória → `agente-dev-back`; LCP/CLS/bundle → `agente-dev-front`/`agente-ux-ui`; stack Prometheus/Grafana/OTel no Compose → `agente-devsecops`.

## Armadilhas Conhecidas
- `k6` e `lighthouse` podem não estar instalados globalmente no ambiente local — classificar execuções ausentes como `Pendente` ou `Não aplicável` (pré-código), nunca fabricar métricas.
- Nunca rodar testes de carga contra ambientes produtivos sem autorização explícita e janela controlada.
- Não carregar guias de PRD, Changesets ou Terraform — manter contexto focado em desempenho e observabilidade.
