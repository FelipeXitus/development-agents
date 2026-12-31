# Guia de SemVer, Conventional Commits, Changesets e Releases

## 1. Padrão de Branches e Conventional Commits

### Branches Permitidas
- Principais: `main` (protegida)
- Trabalho: `feat/<escopo>`, `fix/<escopo>`, `docs/<escopo>`, `refactor/<escopo>`, `chore/<escopo>`, `release/vX.Y.Z`

### Formato Conventional Commits (`commitlint`)
```text
<tipo>(<escopo-opcional>)[!]: <descrição imperativa curta>
```
Tipos permitidos: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.

## 2. Versionamento Semântico (SemVer 2.0) e Changesets

| Tipo de Mudança | Incremento | Exemplos |
| --- | --- | --- |
| **Breaking Change** (`!` ou rodapé `BREAKING CHANGE:`) | **MAJOR** (`X.0.0`) | Remoção/alteração incompatível em contrato OpenAPI/GraphQL ou schema público |
| **Nova capacidade compatível** (`feat`) | **MINOR** (`x.Y.0`) | Novo endpoint, nova feature de UI, novo agente ativo |
| **Correção compatível** (`fix`, `perf`, patch CVE) | **PATCH** (`x.y.Z`) | Bugfix, ajuste de segurança sem quebra de contrato, otimização interna |

- Em monorepo Turborepo (a partir do primeiro código em `apps/`/`packages/`), utilizar **Changesets** (`.changeset/`) para coordenar bumps de versão e geração determinística de `CHANGELOG.md`.

## 3. Critérios Go/No-Go de Release

Uma release só recebe status **GO** quando todos os itens abaixo estiverem `Validado` (ou `Não aplicável` justificado):
1. `scripts/run-quality-gates.ps1` com `blockingFailures: 0`.
2. Zero defeitos `Bloqueantes`/`Críticos` em `docs/qa/` e `docs/review/`.
3. Zero CVEs `Críticas` sem mitigação em `docs/tech-health/`.
4. Contratos OpenAPI/Swagger, ADRs e `docs/functional/` sincronizados com o que está sendo liberado.
5. `CHANGELOG.md` atualizado e aprovação humana registrada no checklist de release.
