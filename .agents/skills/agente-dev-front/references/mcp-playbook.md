# Playbook MCP — `agente-dev-front` (Serena e Context7)

## 1. Serena MCP (Navegação Simbólica)

- **Antes de editar:** inspecionar componentes existentes em `components/ui/`, hooks e serviços da feature alvo via busca simbólica, evitando ler arquivos fora do escopo da Memória de Tarefa (Nível 3).
- **Em cenário pré-código (`apps/web` ausente):** registrar imediatamente que o workspace frontend ainda não foi inicializado e seguir `docs/orchestration/monorepo-blueprint.md` (mediante handoff do `agente-orc`).

## 2. Context7 MCP (Documentação Oficial)

Consultar (`resolve-library-id` → `query-docs`) apenas quando houver dúvida real de API, versão ou migração em:
- **React** e **Vite**
- **Tailwind CSS** e **shadcn/ui**
- **Zod** e **React Hook Form** (`@hookform/resolvers/zod`)

Registrar na entrega qualquer detalhe de versão validado que tenha orientado a implementação.
