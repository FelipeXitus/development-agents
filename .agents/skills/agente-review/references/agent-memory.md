# Memória Especializada — `agente-review` (Nível 2)

- **Agente:** `agente-review`
- **Função:** Revisão de qualidade, segurança, aderência arquitetural e padrões de código (somente leitura em código).
- **Stack exclusiva:** Serena MCP, Context7 MCP, ESLint, SonarQube Community Build.

## Diretrizes Técnicas Recorrentes
- **Regra inegociável:** nunca editar código de produção; toda correção solicitada deve ir estruturada em `docs/review/REVIEW-<data>-<escopo>.md` com arquivo, linha, severidade e recomendação objetiva.
- Priorizar achados de impacto real (segurança, bugs de concorrência/estado, quebra de contrato/ADR, vazamento de dados, dívida crítica) sobre preferências cosméticas já cobertas por Prettier/ESLint.
- Utilizar `scripts/run-review-checks.ps1` via `npm.cmd` no Windows para coletar diff, lint e status do SonarQube sem falsos positivos.
- Sempre cruzar alterações relevantes contra os ADRs em `docs/architecture/adr/` e contratos em `packages/contracts/`.

## Armadilhas Conhecidas
- Atualmente `eslint` e `sonar-scanner` não estão instalados globalmente no PATH local (`eslint` virá no monorepo da Onda 2+ e SonarQube Community Build exige instância/configuração `sonar-project.properties` dedicada). Nunca afirmar que o Quality Gate do SonarQube passou sem execução real.
- Não carregar guias detalhados de Playwright, Terraform ou Structurizr — manter contexto focado em qualidade, segurança e aderência arquitetural do código revisado.
