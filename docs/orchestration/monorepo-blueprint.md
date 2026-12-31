# Blueprint do Monorepo Turborepo (12 Agentes)

- **Responsável pela Coordenação:** `agente-orc`
- **Status:** Atualizado na Fase A (alinhado à separação `agente-database` / `agente-dev-back` e `agente-ux-ui` / `agente-dev-front`)

---

## 1. Topologia Alvo de Workspaces e Propriedade Exclusiva

```text
.
├── package.json                  # Workspaces npm + scripts raiz delegados ao Turborepo (agente-orc)
├── turbo.json                    # Grafo de tarefas: build, lint, typecheck, test, test:e2e, storybook
├── apps/
│   ├── api/
│   │   ├── prisma/               # schema.prisma, migrations/, seeds/SQL (dono: agente-database)
│   │   └── src/                  # NestJS + TS + JWT/RBAC + OpenAPI + GraphQL (dono: agente-dev-back)
│   └── web/
│       └── src/                  # React + Vite + Zod + React Hook Form (dono: agente-dev-front)
└── packages/
    ├── ui/                       # Design System: tokens Tailwind, Radix UI, shadcn/ui, Storybook (dono: agente-ux-ui)
    ├── contracts/                # Schemas Zod, DTOs/tipos compartilhados e contratos de API (coordenado: agente-orc)
    └── eslint-config/            # Regras compartilhadas de ESLint + Prettier + segurança
```

## 2. Contrato de Scripts Raiz

Quando o monorepo for inicializado no primeiro projeto de produto, o `package.json` raiz deverá expor:
- `npm run build` → `turbo run build`
- `npm run lint` → `turbo run lint`
- `npm run typecheck` → `turbo run typecheck`
- `npm run test` → `turbo run test`
- `npm run test:e2e` → `turbo run test:e2e`
- `npm run storybook` / `npm run build-storybook` → delegados a `packages/ui` (`agente-ux-ui`)

## 3. Integração com Infraestrutura Local e CI/CD (`agente-devsecops`)

1. **Docker Compose (`infra/docker/docker-compose.local.yml`):** preparado para evoluir na Onda 6/7 para `pgvector/pgvector:pg16` (atendendo aplicação + RAG vetorial) e `pgAdmin` sob `--profile tools`.
2. **CI/CD (`.github/workflows/`):** `ci-governance.yml` já valida governança, segredos, Compose e aciona `npm audit` automaticamente assim que `package-lock.json` existir.
