# Memória Especializada — `agente-dev-front` (Nível 2)

- **Agente:** `agente-dev-front`
- **Função:** Desenvolvimento e implementação de interfaces e aplicações frontend com React.
- **Stack exclusiva:** Serena, Context7, React, TypeScript (`strict`), Vite, Tailwind CSS, shadcn/ui, ESLint, Prettier, Zod, React Hook Form.

## Diretrizes Técnicas Recorrentes
- Organizar `apps/web/src/` por feature (`features/<dominio>/{components,hooks,schemas,services,pages}`) consumindo primitivos e tokens do Design System em `packages/ui/` (propriedade exclusiva do `agente-ux-ui`).
- Todo formulário deve usar **React Hook Form + `zodResolver`** com tipos inferidos (`z.infer<typeof schema>`) e validação acessível (`aria-invalid`, labels associadas).
- Garantir que todas as telas implementem estados explícitos: `loading`, `empty`, `error` e `unauthorized/forbidden`.
- Em Windows PowerShell local, invocar `npm.cmd` via `scripts/verify-frontend.ps1` para evitar bloqueio de ExecutionPolicy do `npm.ps1`.
- Nunca colocar segredos em `VITE_*` — variáveis `VITE_*` são públicas e incluídas no bundle final do Vite.

## Armadilhas Conhecidas
- Não usar `dangerouslySetInnerHTML` com conteúdo não sanitizado (prevenção de XSS).
- Evitar duplicação de tipos de API: consumir contratos de `packages/contracts/` quando o monorepo estiver ativo.
- Não carregar guias de NestJS/Prisma/Terraform/Structurizr — manter contexto restrito ao domínio frontend.
