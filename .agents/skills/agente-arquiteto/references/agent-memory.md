# Memória Especializada — `agente-arquiteto` (Nível 2)

- **Agente:** `agente-arquiteto`
- **Função:** Interpretar requisitos e definir arquitetura (Especificação Técnica, Diagramas C4/Mermaid e ADRs).
- **Stack exclusiva:** Antigravity, Gemini, Serena MCP, Context7 MCP, Structurizr DSL (`2026.10.26`), Mermaid.

## Diretrizes Técnicas Recorrentes
- Fonte única C4: `docs/architecture/diagrams/c4/workspace.dsl` (nunca duplicar `.dsl` ou C4 manual em Mermaid).
- Sempre rodar `.agents/skills/agente-arquiteto/scripts/structurizr.ps1 -Action all` após alterar o DSL (`validate` bloqueante; `inspect` auditado; `export` atualiza `docs/architecture/diagrams/exports/`).
- No Windows com Java 26+, usar o wrapper `structurizr.ps1` (já injeta `--enable-final-field-mutation=ALL-UNNAMED` e lê `$env:STRUCTURIZR_WAR`).
- Em projetos greenfield (sem código), aplicar *fast-path* no Serena sem buscas simbólicas desnecessárias.
- Para novos projetos desta plataforma, alinhar propostas à stack alvo definida em `docs/memory/global-memory.md` (NestJS/Prisma/PostgreSQL + React/Vite/Tailwind/shadcn/ui + Turborepo), salvo requisito explícito diferente.

## Armadilhas Conhecidas
- Não aprovar ADRs críticos automaticamente (manter status `Proposto` até aprovação humana).
- Ao evoluir `workspace.dsl`, atualizar links em `docs/architecture/adr/` e `docs/architecture/specifications/`.
- Não carregar guias de implementação detalhada de backend/frontend/QA — focar em fronteiras, contratos, RNFs e decisões estruturais.
