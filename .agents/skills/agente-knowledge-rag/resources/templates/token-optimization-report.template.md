# Relatório de Otimização de Tokens e Conhecimento

- **Data:** AAAA-MM-DD
- **Responsável:** `agente-knowledge-rag`
- **Método de Estimativa:** `ceil(caracteres / 4)` (medição determinística local via `token-budget-report.ps1`)

---

## 1. Resumo Executivo de Consumo por Camada

| Camada | Arquivos | Linhas | Tokens Estimados | Limite Alvo | Status |
| --- | --- | --- | --- | --- | --- |
| `always_on` (`AGENTS.md` + `.agents/rules/`) | ... | ... | ... | ≤ 3.500 | ... |
| Memória Nível 1 (`docs/memory/global-memory.md`) | ... | ... | ... | ≤ 1.200 | ... |
| Memórias Nível 2 (média por agente) | ... | ... | ... | ≤ 500 | ... |
| Base indexada total (`knowledge-index.json`) | ... | ... | ... | — | ... |

## 2. Impacto da Recuperação Seletiva (RAG Local vs. Leitura Completa)

- Comparativo entre carregar toda a base documental vs. recuperar *top-5* trechos via `retrieve-context.ps1`.

## 3. Alertas e Recomendações de Otimização

- Listar qualquer arquivo acima do orçamento-alvo e ação recomendada.
