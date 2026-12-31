# Governança de Software e Releases (`docs/governance/`)

Este diretório é gerenciado exclusivamente pelo **`agente-governance`** (em modo somente leitura sobre código de negócio) e concentra o catálogo de Quality Gates, relatórios de governança, checklists Go/No-Go de release, matrizes auditáveis de rastreabilidade e evidências de auditoria.

---

## Artefatos Gerenciados

- **[quality-gates.md](quality-gates.md):** especificação dos 8 Quality Gates automatizados (`QG-01` a `QG-08`).
- **[quality-gates-report.json](quality-gates-report.json):** relatório JSON da última execução real de `scripts/run-quality-gates.ps1 -WriteReport`.
- **`CHANGELOG.md` (raiz):** histórico de mudanças seguindo Keep a Changelog e SemVer 2.0.

## Execução Local

```powershell
# Auditoria de governança (commits, SemVer, CHANGELOG, docs-sync e release-ready)
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-governance/scripts/verify-governance.ps1" -Action all

# Executar todos os Quality Gates (QG-01..QG-08)
powershell -ExecutionPolicy Bypass -File "scripts/run-quality-gates.ps1" -WriteReport
```
