# Guia de Backlog Estruturado (JSON/YAML) e GitHub Issues/Projects

## 1. Estrutura de Backlog em JSON/YAML

Quando o projeto precisar integrar o backlog a scripts ou ao GitHub, manter `requirements/backlog.json` (ou `backlog.yaml`) sincronizado com `requirements/backlog.md`:

```json
{
  "product": "Nome do Produto",
  "prd": "PRD-001",
  "updatedAt": "2026-12-31",
  "items": [
    {
      "id": "US-001",
      "title": "Criar pedido com itens válidos",
      "priority": "Must",
      "status": "Ready",
      "requirements": ["RF-01", "RN-01"],
      "dependsOn": [],
      "labels": ["type:story", "priority:must"],
      "githubIssue": null
    }
  ]
}
```

## 2. Convenções para GitHub Issues e GitHub Projects (`gh` CLI)

### Labels Padronizadas
- **Tipo:** `type:epic`, `type:story`, `type:bug`, `type:nfr`
- **Prioridade:** `priority:must`, `priority:should`, `priority:could`
- **Status de Refinamento:** `status:needs-clarification`, `status:ready-for-arch`, `status:ready-for-dev`

### Política de Segurança e Confirmação
- Operações **somente leitura** (`gh auth status`, `gh issue list`, `gh project list`) podem ser usadas para diagnóstico quando o usuário solicitar consulta ao GitHub.
- Operações de **escrita remota** (`gh issue create`, `gh issue edit`, `gh project item-add`) exigem **confirmação explícita do usuário** antes da execução.
- Se `gh` não estiver autenticado ou o repositório não possuir remoto GitHub configurado, registrar a sincronização como `Pendente` e manter o backlog completo localmente em `requirements/`.
