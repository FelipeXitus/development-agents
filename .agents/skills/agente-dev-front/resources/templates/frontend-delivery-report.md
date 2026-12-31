# Relatório de Entrega Frontend — <Feature / Tarefa>

- **Data:** AAAA-MM-DD
- **Agente:** `agente-dev-front`
- **Tarefa / Handoff:** `TASK-NNN` / `HANDOFF-...`
- **Próximos Consumidores:** `agente-qa`, `agente-review`

---

## 1. Resumo da Implementação

- **Rotas / Telas e Componentes criados ou alterados:** ...
- **Schemas Zod e Formulários:** ...
- **Contratos de API consumidos:** ...
- **Variáveis públicas `VITE_*` adicionadas em `.env.example`:** ... (sem segredos)

## 2. Validações Executadas (`verify-frontend.ps1`)

| Verificação | Comando | Resultado (`Validado` / `Falhou` / `Pendente` / `Não aplicável`) | Evidência |
| --- | --- | --- | --- |
| Segurança `VITE_*` | Varredura de prefixo `VITE_` | ... | ... |
| Lint | `npm.cmd run lint` | ... | ... |
| Typecheck | `npm.cmd run typecheck` | ... | ... |
| Build Vite | `npm.cmd run build` | ... | ... |

## 3. Pontos de Atenção para QA e Review

- Fluxos de usuário cobertos, estados de erro/vazio/carregamento, acessibilidade e pendências conhecidas.
