# Saúde Tecnológica e Vulnerabilidades (`docs/tech-health/`)

Este diretório é gerenciado exclusivamente pelo **`agente-tech-health`** (em modo somente leitura sobre código de produção e pipelines) e concentra inventário de dependências, relatórios de CVEs, calendário EOL, análises de impacto e recomendações de atualização enviadas ao **`agente-po`**.

---

## Artefatos Gerenciados

- **[dependencies-inventory.json](dependencies-inventory.json):** inventário determinístico dos runtimes, imagens Docker, GitHub Actions e dependências do workspace.
- **[eol-calendar.md](eol-calendar.md):** calendário de acompanhamento de fim de suporte (EOL) da stack ativa.

## Execução Local

```powershell
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-tech-health/scripts/check-tech-health.ps1" -Action all -WriteInventory
```
