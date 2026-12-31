# Playbook MCP — `agente-review` (Serena e Context7)

## 1. Serena MCP (Inspeção Estrutural Somente Leitura)

- Usar busca simbólica e referências cruzadas para avaliar:
  - Impacto de alterações em interfaces públicas, DTOs e contratos compartilhados.
  - Acoplamento indevido entre módulos (`apps/api` ↔ `apps/web` ou imports cruzados quebrando fronteiras).
  - Chamadores de funções/serviços modificados para detectar regressões sutis.
- Nunca acionar ferramentas de edição do Serena durante uma revisão de código.

## 2. Context7 MCP (Confirmação de Boas Práticas)

Consultar (`resolve-library-id` → `query-docs`) antes de emitir achados sobre APIs de frameworks (NestJS, Prisma, React, Vite, Zod, ESLint, SonarQube) quando houver dúvida de versão ou depreciação, evitando falsos positivos no relatório de revisão.
