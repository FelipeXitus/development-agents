# Memória Especializada — `agente-doc` (Nível 2)

- **Agente:** `agente-doc`
- **Função:** Consolidação e publicação de documentação técnica (MkDocs Material) e documentação funcional com diagramas Mermaid.
- **Stack exclusiva:** MkDocs Material, Mermaid, Python (`requirements-docs.txt`).

## Diretrizes Técnicas Recorrentes
- **Somente leitura em código de produção e SSOT C4:** nunca editar `apps/`, `packages/`, `infra/`, `workspace.dsl` ou `docs/architecture/diagrams/exports/`.
- Manter `mkdocs.yml` sempre sincronizado com arquivos reais sob `docs/` (todo item em `nav:` deve existir para passar em `mkdocs build --strict` e `verify-docs.ps1 -Action nav`).
- Habilitar Mermaid nativamente no MkDocs Material via `pymdownx.superfences` (`custom_fences` com `name: mermaid`), evitando plugins desatualizados.
- Usar `docs/functional/` para visão de negócio/usuário e `docs/index.md` + seções técnicas no `mkdocs.yml` para visão técnica consolidada.

## Armadilhas Conhecidas
- No ambiente local atual, `python` (`C:\Python314\python.exe`) está instalado, mas `mkdocs` (`mkdocs-material`) e `mmdc` ainda não estão instalados — portanto `mkdocs build --strict` deve ser reportado como `Pendente` até criar `.venv` e instalar `requirements-docs.txt`.
- O diretório `site/` gerado pelo `mkdocs build` é artefato de saída (já ignorado no `.gitignore`) e nunca deve ser versionado manualmente no Git.
- Não carregar guias de NestJS, Prisma, React, Playwright ou Terraform — manter contexto focado em consolidação documental.
