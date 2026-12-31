# Blueprint do Monorepo Turborepo (Preparação para Onda 2)

- **Responsável pela Coordenação:** `agente-orc`
- **Status:** Planejado / Pronto para inicialização na Onda 2 (`agente-dev-back` + `agente-dev-front`)

---

## 1. Topologia Alvo de Workspaces

```text
.
├── package.json              # Workspaces npm + scripts raiz delegados ao Turborepo
├── turbo.json                # Grafo de tarefas (build, lint, typecheck, test, test:e2e)
├── apps/
│   ├── api/                  # NestJS + TypeScript + Prisma + OpenAPI/Swagger + GraphQL (agente-dev-back)
│   └── web/                  # React + TypeScript + Vite + Tailwind CSS + shadcn/ui + Zod + RHF (agente-dev-front)
└── packages/
    ├── contracts/            # Schemas Zod, DTOs/tipos compartilhados e contratos de API
    └── eslint-config/        # Regras compartilhadas de ESLint + Prettier + segurança
```

## 2. Contrato de Scripts Raiz (Onda 2)

Quando o monorepo for inicializado, o `package.json` raiz deverá expor:
- `npm run build` → `turbo run build`
- `npm run lint` → `turbo run lint`
- `npm run typecheck` → `turbo run typecheck`
- `npm run test` → `turbo run test`
- `npm run test:e2e` → `turbo run test:e2e`

## 3. Integração com CI/CD (`agente-devsecops`)

Assim que `package.json`, `package-lock.json` e `turbo.json` forem criados na Onda 2:
1. O job `Auditoria de dependências` em `.github/workflows/ci-governance.yml` será ativado automaticamente pelo gate `hashFiles('package-lock.json') != ''`.
2. Será adicionado o workflow `.github/workflows/ci-monorepo.yml` executando `turbo run lint typecheck test build` em pull requests.
