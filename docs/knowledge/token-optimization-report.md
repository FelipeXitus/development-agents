# Relatório de Otimização de Tokens e Conhecimento

- **Data da Medição:** 2027-01-01
- **Responsável:** `agente-knowledge-rag`
- **Método:** Estimativa determinística `ceil(caracteres / 4)` via `token-budget-report.ps1`

---

## 1. Consumo Medido por Camada

| Camada | Arquivos | Linhas | Tokens Estimados | Meta | Status |
| --- | --- | --- | --- | --- | --- |
| `always_on` (`AGENTS.md` + `.agents/rules/`) | 3 | 120 | ~2203 | <= 3.500 | Dentro da Meta |
| Memória Nível 1 (`global-memory.md`) | 1 | 37 | ~586 | <= 1.200 | Dentro da Meta |
| Skills ativas (média `SKILL.md`) | 15 | — | ~1395 / skill | <= 1.800 | Dentro da Meta |
| Memórias Nível 2 (média `agent-memory.md`) | 15 | — | ~382 / agente | <= 500 | Dentro da Meta |
| Base indexada total (`knowledge-index.json`) | 30 | — | ~28214 | Sob demanda (RAG) | Validado |

## 2. Detalhamento por Agente Ativo (Progressive Disclosure)

| Agente | `SKILL.md` (linhas / tokens) | Memória Nível 2 (linhas / tokens) |
| --- | --- | --- |
| `agente-arquiteto` | 91 / ~1781 | 18 / ~378 |
| `agente-database` | 70 / ~1425 | 17 / ~393 |
| `agente-dev-back` | 74 / ~1366 | 18 / ~418 |
| `agente-dev-front` | 68 / ~1262 | 18 / ~360 |
| `agente-devsecops` | 79 / ~1457 | 17 / ~338 |
| `agente-doc` | 64 / ~1275 | 17 / ~381 |
| `agente-governance` | 62 / ~1364 | 17 / ~416 |
| `agente-knowledge-rag` | 76 / ~1624 | 17 / ~400 |
| `agente-orc` | 82 / ~1704 | 17 / ~382 |
| `agente-performance` | 60 / ~1312 | 17 / ~384 |
| `agente-po` | 72 / ~1508 | 18 / ~383 |
| `agente-qa` | 66 / ~1116 | 17 / ~358 |
| `agente-review` | 63 / ~996 | 16 / ~366 |
| `agente-tech-health` | 61 / ~1339 | 17 / ~406 |
| `agente-ux-ui` | 66 / ~1391 | 17 / ~374 |

## 3. Ganho com Recuperação Seletiva (RAG Local)

- **Leitura completa da base documental:** ~28214 tokens (30 documentos ativos).
- **Pacote seletivo típico via `retrieve-context.ps1` (top-5 trechos):** ~450 tokens.
- **Economia estimada por delegação:** **~98.4%** de tokens de contexto documental.

## 4. Alertas e Recomendações

- Nenhum alerta de orçamento: todas as camadas estão dentro das metas definidas.
