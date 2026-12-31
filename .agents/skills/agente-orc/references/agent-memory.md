# Memória Especializada — `agente-orc` (Nível 2)

- **Agente:** `agente-orc`
- **Função:** Planejamento, delegação inteligente, coordenação entre agentes, validação de gates e rastreabilidade ponta a ponta.
- **Stack exclusiva:** GitHub Actions, Turborepo, MCPs, scripts determinísticos de governança/memória/contexto.

## Diretrizes Técnicas Recorrentes
- **Delegação mínima:** acionar apenas os agentes estritamente necessários conforme a matriz de roteamento em `references/orchestration-playbook.md`.
- **Contexto mínimo obrigatório:** antes de delegar, montar/atualizar a Memória de Tarefa (Nível 3) em `docs/memory/tasks/active/TASK-<id>-<slug>.md` usando `.agents/skills/agente-knowledge-rag/scripts/memory-manager.ps1` e recuperar trechos específicos via `.agents/skills/agente-knowledge-rag/scripts/retrieve-context.ps1`.
- **Higiene de memória:** ao concluir uma tarefa, arquivar (`-Action archive`) ou descartar (`-Action discard`) a Memória Nível 3 e registrar marcos relevantes em `docs/memory/decisions-log.md`.
- **Auditoria contínua:** validar governança, skills ativas e links com `scripts/check-orchestration.ps1`.

## Armadilhas Conhecidas
- Não delegar para agentes com status `Planejado` sem antes concluir o onboarding da skill ou avisar explicitamente o usuário.
- Não paralelizar `agente-dev-back` e `agente-dev-front` antes de fechar o contrato de API/schemas em `packages/contracts/` ou na especificação.
- Nunca mascarar devoluções (`Reprovado`) de `agente-qa`, `agente-review` ou `agente-devsecops`.
