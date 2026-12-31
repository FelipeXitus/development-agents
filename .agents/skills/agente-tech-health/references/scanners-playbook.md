# Playbook de Scanners e Fontes (`agente-tech-health`)

## 1. Ferramentas Complementares

| Ferramenta | Escopo | Uso Local vs. CI |
| --- | --- | --- |
| **`npm audit --json`** | Dependências Node.js/npm (`package-lock.json`) | Local (`npm.cmd`) + CI (`QG-03`) |
| **OSV-Scanner** | Lockfiles múltiplos (`package-lock.json`, `requirements-docs.txt`, Docker) contra base OSV | Local (se instalado) + GitHub Actions |
| **Trivy** | Imagens Docker (`pgvector/pgvector:pg16`, imagens de `apps/`), filesystem e IaC Terraform | Local (se instalado) + GitHub Actions |
| **GitHub Security Advisories** | Alertas nativos do repositório (Dependabot alerts / GHSA) | Consulta somente leitura via `gh api` (quando autenticado e com remoto GitHub) |
| **Dependabot / Renovate** | Automação periódica de PRs de atualização (agrupamento por ecossistema, janelas semanais) | Configurado em `.github/dependabot.yml` ou `renovate.json` em coordenação com `agente-devsecops` |

## 2. Política de Honestidade

- Se `osv-scanner` ou `trivy` não estiverem instalados localmente, registrar o controle como `Pendente` — nunca reportar "0 vulnerabilidades" sem execução real do scanner.
- Ao gerar recomendações, sempre diferenciar **vulnerabilidades reais em runtime** de **alertas exclusivos de ferramentas de desenvolvimento**.
