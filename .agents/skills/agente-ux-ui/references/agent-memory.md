# Memória Especializada — `agente-ux-ui` (Nível 2)

- **Agente:** `agente-ux-ui`
- **Função:** Design de interfaces, experiência do usuário, fluxos de navegação, Design System (`packages/ui/`), tokens, Storybook e acessibilidade WCAG 2.1 AA.
- **Stack exclusiva:** Gemini, Antigravity, React, TypeScript (`strict`), Tailwind CSS, `shadcn/ui`, Radix UI, Storybook, WCAG (`2.1 AA`), Mermaid.

## Diretrizes Técnicas Recorrentes
- Propriedade exclusiva sobre `docs/design/` e `packages/ui/`; `agente-dev-front` consome `packages/ui/` dentro de `apps/web/src/`.
- Todo componente em `packages/ui/` deve ser apresentacional puro (zero `fetch`/axios/regras de negócio), tipado com TypeScript estrito, baseado em primitivos acessíveis Radix UI / `shadcn/ui` e coberto por história Storybook.
- Garantir contraste WCAG 2.1 AA (≥ 4.5:1 texto normal, ≥ 3:1 texto grande e controles), foco visível (`focus-visible`), navegação completa por teclado e responsividade *mobile-first*.
- No Windows PowerShell local, validar via `scripts/verify-ui-system.ps1` usando `npm.cmd`.

## Armadilhas Conhecidas
- Nunca usar apenas cor para transmitir estado/erro (combinar ícone, texto e `aria-invalid`/`aria-describedby`).
- Evitar customizações rígidas que quebrem a acessibilidade nativa do Radix UI (ex.: remover `DialogTitle` ou suprimir `outline` de foco sem alternativa visível).
- Não carregar guias de NestJS, Prisma, PostgreSQL ou Terraform — manter contexto focado em UX/UI, Design System e acessibilidade.
