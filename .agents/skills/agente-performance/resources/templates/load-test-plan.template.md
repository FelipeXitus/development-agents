# Plano de Teste de Carga (k6 OSS) — <Sistema / Endpoint>

- **Data:** AAAA-MM-DD
- **Responsável:** `agente-performance`
- **Script k6:** `tests/performance/k6/<nome>.js`
- **Ambiente Alvo:** Local Docker | Staging (nunca produção sem autorização explícita)

---

## 1. Cenários e Perfil de Carga

| Tipo | VUs / RPS Alvo | Duração | Endpoints / Jornadas |
| --- | --- | --- | --- |
| Smoke | 2 VUs | 1m | ... |
| Load | ... | 10m | ... |
| Stress | rampa até ... | 15m | ... |

## 2. Thresholds de Aprovação

- Taxa de erro HTTP (`http_req_failed`): `< 1%`
- Latência P95 / P99: conforme `docs/performance/performance-budgets.json`

## 3. Pré-requisitos e Massa de Dados

- Volume mínimo sintético no PostgreSQL, isolamento de ambiente e coleta Prometheus/OTel ativa.
