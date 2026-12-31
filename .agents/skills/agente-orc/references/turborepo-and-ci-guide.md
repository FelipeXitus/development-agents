# Guia de Coordenação — Turborepo, GitHub Actions e MCP

## 1. Estrutura Alvo do Monorepo (Turborepo)

Quando a fase de implementação (Onda 2) for iniciada, o `agente-orc` coordena a estrutura raiz do monorepo conforme `docs/orchestration/monorepo-blueprint.md`:

```text
apps/
├── api/          # Backend NestJS + Prisma (propriedade principal: agente-dev-back)
└── web/          # Frontend React + Vite + Tailwind + shadcn/ui (propriedade principal: agente-dev-front)
packages/
├── contracts/    # Tipos compartilhados, schemas Zod / contratos OpenAPI (coordenação: agente-orc)
└── eslint-config/# Configurações compartilhadas de lint/formatação
```

### Pipeline de Tarefas Recomendado (`turbo.json`)
- `build`: depende de `^build` (`dependsOn: ["^build"]`), com outputs em `dist/**`.
- `lint`: executa ESLint em todos os workspaces sem depender de build completo.
- `typecheck`: executa `tsc --noEmit` em todos os workspaces.
- `test`: executa testes unitários (`Vitest`/`Jest`) com relatório de cobertura.
- `test:e2e`: executado sob demanda/gate de QA (`Playwright`/`Newman`).

## 2. Coordenação com GitHub Actions

- **Workflows de governança e validação** vivem em `.github/workflows/`.
- O `agente-orc` define **quais gates são obrigatórios** por fase (ex.: governança + links na Onda 1; lint + typecheck + testes + SAST/SCA a partir da Onda 2).
- A implementação detalhada de segurança, contêineres e infraestrutura nos workflows é responsabilidade do `agente-devsecops`.

## 3. Uso de MCPs na Orquestração

- **Inspeção antes de delegar:** verificar artefatos reais no repositório antes de redigir handoffs (evitar delegações baseadas em suposições).
- **MCPs especializados (Serena, Context7, GitHub):** acionar apenas para verificar estado real do workspace, PRs/issues/actions ou confirmar compatibilidade de ferramentas de orquestração.
- **Indisponibilidade:** registrar explicitamente qualquer MCP ou CLI indisponível como limitação/pendência no relatório consolidado.
