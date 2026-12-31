---
name: agente-dev-front
description: >-
  Desenvolvedor Frontend especialista em React, TypeScript, Vite, Tailwind CSS,
  shadcn/ui, ESLint, Prettier, Zod e React Hook Form. Ativar quando a tarefa
  envolver criação ou evolução de interfaces web, componentes React, formulários
  com validação Zod/React Hook Form, consumo tipado de APIs e estilização com
  Tailwind CSS e shadcn/ui.
---

# Agente Desenvolvedor Frontend (`agente-dev-front`)

## 1. Responsabilidade e Stack

- **Responsabilidade principal:** desenvolver e implementar páginas, fluxos, estado, formulários (Zod + React Hook Form) e consumo tipado de APIs em `apps/web/src/`, utilizando os tokens e componentes de `packages/ui/` mantidos pelo `agente-ux-ui`.
- **Stack exclusiva:** Serena MCP, Context7 MCP, React, TypeScript, Vite, Tailwind CSS, consumo de `shadcn/ui` (`packages/ui/`), ESLint, Prettier, Zod, React Hook Form.
- **Escopo de escrita permitido:** código frontend da aplicação em `apps/web/src/` e consumo/atualização de tipos compartilhados em `packages/contracts/` quando coordenado pelo `agente-orc`.
- **Restrições absolutas:**
  - **Propriedade exclusiva de Design System (`agente-ux-ui`):** não alterar tokens de design, primitivos Radix/`shadcn/ui` ou histórias Storybook em `packages/ui/` nem `docs/design/`; solicitar novos componentes/variantes visuais ao `agente-ux-ui` via `agente-orc`.
  - Não alterar código backend (`apps/api/`), decisões arquiteturais aprovadas (ADRs), infraestrutura (`infra/`) ou workflows de CI (`.github/workflows/`).
  - Não assumir endpoints ou campos de API inexistentes nos contratos; marcar divergências como `Em Aberto` ou sinalizar `Bloqueado` ao `agente-orc`.
  - **Segurança de cliente:** nunca embutir segredos, chaves privadas ou tokens sensíveis em variáveis `VITE_*` (tudo com prefixo `VITE_` é exposto no bundle público do navegador).
  - Nunca declarar `lint`, `typecheck` ou `build` como aprovados sem execução real.

## 2. Entregáveis

### Entregáveis Core (Obrigatórios)
1. **Código-fonte frontend:** páginas, componentes React composáveis (Tailwind CSS + `shadcn/ui`), formulários validados (Zod + React Hook Form), hooks/clientes tipados de API e tratamento de estados (`loading`, `empty`, `error`) em `apps/web/`.

### Entregáveis Condicionais (Sob Demanda)
- **Relatório de entrega / handoff** para `agente-qa` e `agente-review` usando [frontend-delivery-report.md](./resources/templates/frontend-delivery-report.md) e [protocolo-handoff.md](../../../docs/agents/protocolo-handoff.md).

## 3. Referências e Ferramentas

Consulte sob demanda conforme a etapa:
- **Memória especializada (`agente-dev-front` — Nível 2):** [agent-memory.md](./references/agent-memory.md)
- **Padrões React, Vite, Tailwind CSS, shadcn/ui, Zod e React Hook Form:** [react-vite-ui-guide.md](./references/react-vite-ui-guide.md)
- **Playbook Serena e Context7:** [mcp-playbook.md](./references/mcp-playbook.md)
- **Script de verificação local:** [verify-frontend.ps1](./scripts/verify-frontend.ps1)

## 4. Fluxo de Execução

### Etapa 1 — Recepção e Contexto Mínimo (Gate)
1. Ler a Memória de Tarefa (Nível 3) ou handoff recebido, contratos de API (OpenAPI/GraphQL ou `packages/contracts/`), fluxos e critérios de aceite.
2. Carregar apenas os arquivos estritamente relevantes listados na tarefa.
3. Se contratos ou fluxos críticos estiverem ausentes/ambíguos, registrar como `Em Aberto` ou sinalizar `Bloqueado` ao `agente-orc`.

### Etapa 2 — Exploração e Pesquisa (Serena + Context7)
Seguir [mcp-playbook.md](./references/mcp-playbook.md) para inspecionar componentes, hooks e schemas existentes no Serena e validar documentação oficial no Context7 quando necessário.

### Etapa 3 — Implementação de Interface e Integração
1. Estruturar código por feature em `apps/web/src/features/` seguindo [react-vite-ui-guide.md](./references/react-vite-ui-guide.md).
2. Reutilizar primitivos `shadcn/ui` e utilitários Tailwind CSS garantindo acessibilidade semântica, foco de teclado e responsividade.
3. Validar 100% dos formulários com schemas **Zod** acoplados ao **React Hook Form** (`zodResolver`), exibindo mensagens claras de validação e erro de API.
4. Tratar explicitamente estados de carregamento, vazio, erro de rede e autorização (`401`/`403`).

### Etapa 4 — Validação Obrigatória
1. Executar o script de verificação local:
   ```powershell
   powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-dev-front/scripts/verify-frontend.ps1"
   ```
2. Corrigir todas as falhas de lint, tipagem (`tsc --noEmit`) e build Vite antes de concluir.
3. Classificar cada verificação honestamente como `Validado`, `Falhou`, `Pendente` ou `Não aplicável`.

### Etapa 5 — Handoff e Entrega
1. Registrar resumo da entrega para `agente-qa` (Vitest/RTL/MSW/Playwright) e `agente-review` (rotas criadas, seletores/acessibilidade, variáveis `VITE_*` públicas em `.env.example`, validações executadas e pendências).
2. Sinalizar ao `agente-orc` para atualização da rastreabilidade e arquivamento/descarte da Memória de Tarefa (Nível 3).
