# Playbook de Orquestração Multiagente

## 1. Regras de Sequenciamento e Paralelismo Seguro

### Fluxo Padrão de Entrega
1. **Arquitetura (`agente-arquiteto`):** requisitos → especificação técnica, `workspace.dsl`, diagramas Mermaid e ADRs.
2. **Base de Ambiente e CI (`agente-devsecops`):** pode iniciar em paralelo à arquitetura assim que a stack estiver definida (Docker local, `.env.example`, CI base).
3. **Implementação (`agente-dev-back` e `agente-dev-front`):**
   - Podem trabalhar em **paralelo** assim que os contratos de API (OpenAPI/GraphQL) e o handoff arquitetural estiverem fechados.
   - Alterações em `packages/` compartilhados (ex.: tipos, schemas Zod/DTOs) devem ser coordenadas pelo `agente-orc` antes de bifurcar tarefas paralelas.
4. **Qualidade e Revisão (`agente-qa` e `agente-review`):**
   - Executam em paralelo sobre a entrega implementada e compilável.
   - `agente-qa` valida comportamento (API, integração, componente, E2E e cobertura).
   - `agente-review` valida qualidade estática, segurança, aderência aos ADRs e padrões (ESLint + SonarQube).
5. **Consolidação Documental (`agente-doc`):** consolida documentação técnica e funcional em MkDocs Material após estabilização dos contratos e aprovação dos gates.

---

## 2. Gestão de Loops de Correção

Quando `agente-qa`, `agente-review` ou `agente-devsecops` reprovarem uma entrega:
1. **Nunca mascarar ou pular o defeito.** Marcar o handoff da etapa como `Reprovado`.
2. **Classificar a causa raiz:**
   - Falha de contrato ou decisão estrutural → retornar ao `agente-arquiteto` antes de corrigir código.
   - Defeito funcional/código backend → delegar correção ao `agente-dev-back`.
   - Defeito funcional/interface frontend → delegar correção ao `agente-dev-front`.
   - Falha de pipeline/contêiner/segurança de infra → delegar ao `agente-devsecops`.
3. **Revalidação obrigatória:** após a correção, reexecutar o gate que reprovou a etapa e atualizar a matriz de rastreabilidade.

---

## 3. Critérios de Escalonamento para Decisão Humana

O `agente-orc` deve pausar e solicitar decisão explícita do usuário quando:
- Houver requisitos críticos ou RNFs conflitantes/ausentes sem autorização para seguir com premissas.
- Um ADR estrutural estiver em status `Proposto` com alto impacto de custo, segurança ou lock-in.
- Uma revisão ou auditoria apontar vulnerabilidade `Crítica` ou `Alta` sem mitigação imediata.
- Um agente necessário para a etapa ainda estiver `Planejado` (sem skill ativa em `.agents/skills/`).
