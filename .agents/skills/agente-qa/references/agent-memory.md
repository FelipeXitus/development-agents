# Memória Especializada — `agente-qa` (Nível 2)

- **Agente:** `agente-qa`
- **Função:** Criação e execução de testes automatizados (API, componente, integração e E2E), cobertura e relatório de defeitos.
- **Stack exclusiva:** Vitest, React Testing Library, MSW, `jest-dom`, Jest, Playwright, Newman.

## Diretrizes Técnicas Recorrentes
- No ambiente Windows local, executar via `npm.cmd` / `npx.cmd` dentro de `scripts/run-qa-checks.ps1` (evita bloqueio de ExecutionPolicy do `npm.ps1`).
- Priorizar queries acessíveis no React Testing Library e Playwright (`getByRole`, `getByLabelText`, `getByText`) em vez de seletores frágeis de CSS/classe.
- Usar **MSW** (Mock Service Worker) para interceptar chamadas HTTP no frontend com payloads fiéis aos contratos OpenAPI/GraphQL, evitando mockar módulos internos excessivamente.
- Sempre reportar métricas reais de cobertura e separar claramente `Validado`, `Falhou`, `Pendente` e `Não aplicável`.

## Armadilhas Conhecidas
- Atualmente `newman` e `playwright` não estão instalados globalmente no PATH local — devem ser providos como devDependencies do monorepo (Onda 2+) ou instalados sob demanda antes de declarar execução.
- Nunca modificar código de negócio em `apps/*/src/` para contornar um teste que falhou — reportar o defeito com passos reproduzíveis ao `agente-orc`.
- Não carregar guias de Terraform, Structurizr ou MkDocs — manter contexto restrito à qualidade e testes.
