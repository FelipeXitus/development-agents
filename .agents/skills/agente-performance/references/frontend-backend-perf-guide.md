# Guia de Performance Frontend (Lighthouse/DevTools) e Backend (k6 OSS)

## 1. Frontend — Core Web Vitals, Lighthouse e Chrome DevTools

### Metas de Referência (Google Core Web Vitals)
- **LCP (Largest Contentful Paint):** ≤ `2.5s` (bom)
- **INP (Interaction to Next Paint):** ≤ `200ms` (bom)
- **CLS (Cumulative Layout Shift):** ≤ `0.1` (bom)
- **TTFB (Time to First Byte):** ≤ `800ms`

### Pontos Principais de Inspeção
- Tamanho de bundle JS/CSS inicial (Vite code-splitting / lazy routes), carregamento de imagens e fontes, re-renderizações desnecessárias no React (Chrome DevTools Performance & Memory tabs) e *memory leaks* em listeners/subscriptions.
- Encaminhar ajustes de tela/bundle ao **`agente-dev-front`** e ajustes de primitivos/animações em `packages/ui/` ao **`agente-ux-ui`**.

## 2. Backend — Testes de Carga e Benchmarks com k6 OSS

Organizar scripts em `tests/performance/k6/`:
- **Smoke Test:** 1–5 VUs por 1 min — valida script e saúde básica antes de carga maior.
- **Load Test:** carga esperada de produção (P95/P99 e taxa de erro < 1%).
- **Stress / Breakpoint Test:** rampa crescente para identificar o ponto de saturação (CPU, RAM, pool PostgreSQL ou event loop Node.js).
- **Soak Test:** carga sustentada prolongada para detectar vazamento de memória ou exaustão de conexões/descritores.

### Thresholds Obrigatórios no Script k6
Definir `thresholds` explícitos alinhados a `docs/performance/performance-budgets.json` (ex.: `http_req_failed: ['rate<0.01']`, `http_req_duration: ['p(95)<300', 'p(99)<800']`).
