# Guia de Classificação de Defeitos e Gates de QA

## 1. Severidade de Defeitos

| Severidade | Critério | Impacto no Gate |
| --- | --- | --- |
| **Bloqueante / Crítico** | Quebra fluxo principal, falha de autenticação/RBAC, corrupção de dados, crash ou regressão severa em contrato público | **Reprova automaticamente** o gate (`Reprovado`) |
| **Alto** | Funcionalidade principal falha em cenário relevante ou validação crítica ausente sem contorno seguro | **Reprova** o gate salvo exceção explícita aprovada pelo usuário |
| **Médio** | Comportamento incorreto em fluxo secundário ou inconsistência visual/UX com contorno claro | `Aprovado com Ressalvas` (correção rastreada) |
| **Baixo** | Ajuste menor de texto, layout secundário ou melhoria incremental | Não bloqueia; registrar no backlog |

## 2. Estrutura Obrigatória de Cada Defeito Reportado

1. **ID:** `BUG-NNN`
2. **Severidade e Camada:** ex.: `Alto | Backend API (POST /api/v1/...)`
3. **Requisito / Critério Violado:** ex.: `RF-04`
4. **Passos para Reproduzir:** sequência exata e determinística (comando, endpoint/payload ou ação de UI)
5. **Resultado Esperado vs. Obtido:** evidência objetiva (status code, corpo da resposta, log ou erro do teste)
6. **Agente Sugerido para Correção:** `agente-dev-back`, `agente-dev-front`, `agente-devsecops` ou `agente-arquiteto`
