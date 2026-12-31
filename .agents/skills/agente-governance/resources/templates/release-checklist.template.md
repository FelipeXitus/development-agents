# Checklist de Release — v<MAJOR>.<MINOR>.<PATCH>

- **Data Alvo:** AAAA-MM-DD
- **Responsável pela Auditoria:** `agente-governance`
- **Tipo SemVer:** MAJOR | MINOR | PATCH
- **Parecer Go/No-Go:** GO | NO-GO | Aguardando Aprovação Humana

---

## 1. Critérios Obrigatórios (Gates)

- [ ] **QG-01..QG-08:** `docs/governance/quality-gates-report.json` com `blockingFailures: 0`
- [ ] **QA e Review:** zero defeitos `Bloqueantes`/`Críticos` em `docs/qa/` e `docs/review/`
- [ ] **Segurança e Tech-Health:** zero CVEs críticas sem mitigação em `docs/security/` e `docs/tech-health/`
- [ ] **ADRs e Arquitetura:** nenhuma decisão crítica em status `Proposto` não aprovada
- [ ] **Contratos e Documentação:** OpenAPI/Swagger, `docs/functional/`, `mkdocs.yml` e `CHANGELOG.md` atualizados
- [ ] **Conventional Commits / Changesets:** histórico consistente com o bump SemVer proposto

## 2. Escopo da Release (Rastreabilidade)

- **PRDs / Histórias incluídas:** ...
- **ADRs relacionados:** ...
- **Breaking Changes:** Nenhum (ou listar com guia de migração)

## 3. Registro Formal de Aprovação

- **Aprovado por (humano):** `Pendente`
- **Data/Hora da aprovação:** `Pendente`
- **Observações / Pendências aceitas:** ...
