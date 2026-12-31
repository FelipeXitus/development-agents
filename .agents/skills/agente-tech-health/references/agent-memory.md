# Memória Especializada — `agente-tech-health` (Nível 2)

- **Agente:** `agente-tech-health`
- **Função:** Monitoramento contínuo de saúde tecnológica, CVEs, dependências desatualizadas, obsolescência/EOL, análise de impacto e recomendações ao `agente-po`.
- **Stack exclusiva:** Gemini, Antigravity, MCP, Dependabot, `npm audit`, OSV-Scanner, Trivy, Renovate, GitHub Security Advisories, GitHub Actions, Markdown, JSON.

## Diretrizes Técnicas Recorrentes
- Propriedade exclusiva sobre `docs/tech-health/`; atua em **somente leitura** em `apps/`, `packages/`, `infra/` e `.github/workflows/`.
- Manter `docs/tech-health/dependencies-inventory.json` atualizado via `scripts/check-tech-health.ps1 -WriteInventory` (cobrindo Node, Docker base images, Python docs e `package.json` quando existir).
- Toda recomendação de atualização relevante deve ser enviada como mensagem formal `ADVISORY` ao `agente-po` (com risco, impacto de *breaking changes* e prazo/SLA sugerido).
- Nunca duplicar o trabalho operacional de pipelines do `agente-devsecops` — coordenar ajustes em `.github/workflows/` ou `dependabot.yml`/`renovate.json` via handoff.

## Armadilhas Conhecidas
- Nunca inventar códigos CVE, pontuações CVSS ou datas EOL sem verificação em fonte oficial; marcar campos não verificados como `Em Aberto`.
- No ambiente Windows local, `osv-scanner` e `trivy` podem não estar instalados — classificar honestamente como `Pendente` até instalação local ou execução via GitHub Actions.
- Não carregar guias de UX/UI, Prisma DDL ou MkDocs editorial — manter foco em risco tecnológico, segurança de dependências e ciclo de vida.
