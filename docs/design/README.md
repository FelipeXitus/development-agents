# UX/UI e Design System (`docs/design/`)

Este diretório é gerenciado exclusivamente pelo **`agente-ux-ui`** e concentra wireframes, fluxos de navegação, tokens de design, especificações de interface e diretrizes/checklists de acessibilidade **WCAG 2.1 AA**.

---

## Fronteira de Responsabilidade (Dono Único)

- **`agente-ux-ui`:** dono de `docs/design/` e do Design System em `packages/ui/` (tokens Tailwind/CSS, primitivos Radix UI / `shadcn/ui`, componentes apresentacionais puros e Storybook).
- **`agente-dev-front`:** implementa páginas, estado, formulários (Zod + React Hook Form) e integrações de API em `apps/web/src/`, consumindo `packages/ui/`.
- **`agente-po`:** fornece histórias `US-NNN` e critérios de aceite que orientam os fluxos UX.
- **`agente-qa`:** automatiza testes integrados de acessibilidade e jornadas E2E sobre `apps/web/`.

## Validação Local

```powershell
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-ux-ui/scripts/verify-ui-system.ps1" -Action all
```
