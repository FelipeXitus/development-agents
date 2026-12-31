# Guia de Gargalos SQL e Observabilidade (OTel, Prometheus, Grafana)

## 1. Diagnóstico de Banco de Dados (Somente Leitura)

- **`pg_stat_statements`:** identificar top queries por `total_exec_time`, `mean_exec_time`, `calls` e `shared_blks_read` (maior impacto agregado).
- **`EXPLAIN (ANALYZE, BUFFERS)`:** inspecionar planos de execução em ambiente de teste/staging (para escritas, usar `BEGIN; ... ROLLBACK;`).
- **Fronteira de atuação:** o `agente-performance` **não cria migrations nem edita `schema.prisma`** — envia o plano `EXPLAIN` e a query ofensora via `ADVISORY` ao **`agente-database`** (para índices/DDL) ou ao **`agente-dev-back`** (para eliminar N+1 / over-fetching no Prisma Client).

## 2. Observabilidade — OpenTelemetry, Prometheus e Grafana OSS

### Sinais e Métricas Essenciais
- **RED (Serviços/APIs):** *Rate* (req/s), *Errors* (% 5xx/4xx), *Duration* (histogramas P50/P95/P99).
- **USE (Recursos/Infra):** *Utilization*, *Saturation* e *Errors* de CPU, memória heap Node.js, event loop lag e pool de conexões PostgreSQL.
- **Traces Distribuídos (OpenTelemetry):** propagar `traceparent` entre frontend, NestJS, Prisma/PostgreSQL e chamadas externas para localizar latência exata por span.

### Blueprint para Docker Compose (`--profile observability` — Coordenado com `agente-devsecops`)
Quando a primeira API em `apps/api/` estiver ativa, solicitar ao **`agente-devsecops`** a inclusão sob `--profile observability` em `infra/docker/docker-compose.local.yml` dos serviços:
- **OpenTelemetry Collector** (recebe OTLP gRPC/HTTP da API)
- **Prometheus** (scraping de métricas `/metrics` e do OTel Collector)
- **Grafana OSS** (dashboards versionados RED/USE e painéis PostgreSQL em `127.0.0.1:3001`)
