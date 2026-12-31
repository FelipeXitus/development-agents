# Relatório de Entrega Backend — <Feature / Tarefa>

- **Data:** AAAA-MM-DD
- **Agente:** `agente-dev-back`
- **Tarefa / Handoff:** `TASK-NNN` / `HANDOFF-...`
- **Próximos Consumidores:** `agente-qa`, `agente-review` (e `agente-dev-front` se contrato atualizado)

---

## 1. Resumo da Implementação

- **Módulos / Arquivos criados ou alterados:** ...
- **Endpoints REST / Operações GraphQL:** ...
- **Migrações Prisma:** ... (ou `Não aplicável`)
- **Variáveis de ambiente adicionadas em `.env.example`:** ... (sem valores secretos)

## 2. Validações Executadas (`verify-backend.ps1`)

| Verificação | Comando | Resultado (`Validado` / `Falhou` / `Pendente` / `Não aplicável`) | Evidência |
| --- | --- | --- | --- |
| Prisma schema | `npx.cmd prisma validate` | ... | ... |
| Lint | `npm.cmd run lint` | ... | ... |
| Typecheck | `npm.cmd run typecheck` | ... | ... |
| Testes unitários | `npm.cmd run test` | ... | ... |
| Build | `npm.cmd run build` | ... | ... |

## 3. Pontos de Atenção para QA e Review

- Casos de borda, permissões RBAC, fluxos de erro e pendências conhecidas.
