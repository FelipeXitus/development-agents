# Playbook de Orquestração Multiagente

## 1. Matriz de Delegação Inteligente (Acionar Somente Agentes Necessários)

Antes de acionar múltiplos agentes, classifique a demanda e execute apenas o subconjunto mínimo:

| Tipo de Demanda | Agentes Acionados | Agentes Dispensados |
| --- | --- | --- |
| **Nova iniciativa / produto ponta a ponta** | `agente-po` → `agente-arquiteto` + `agente-ux-ui` → `agente-database` → `agente-dev-back` + `agente-dev-front` → `agente-qa` + `agente-review` → `agente-doc` (+ `agente-knowledge-rag`) | `agente-devsecops` (salvo novo serviço/variável/infra) |
| **Nova demanda de negócio (descoberta/refinamento)** | `agente-po` | Todos os agentes técnicos até PRD/US prontos |
| **Nova feature backend com mudança de banco** | `agente-database` → `agente-dev-back` → `agente-qa` + `agente-review` → `agente-doc` (se mudar API pública) | `agente-arquiteto`, `agente-ux-ui`, `agente-dev-front`, `agente-devsecops` |
| **Nova feature backend sem mudança de schema/arquitetura** | `agente-dev-back` → `agente-qa` + `agente-review` | `agente-po`, `agente-arquiteto`, `agente-database`, `agente-ux-ui`, `agente-dev-front` |
| **Ajuste de Design System / componente visual / WCAG** | `agente-ux-ui` → `agente-dev-front` (se exigir adoção em telas) → `agente-qa` + `agente-review` | `agente-arquiteto`, `agente-database`, `agente-dev-back`, `agente-devsecops` |
| **Ajuste isolado de UI em tela (usando `packages/ui/` existente)** | `agente-dev-front` → `agente-qa` + `agente-review` | `agente-po`, `agente-arquiteto`, `agente-ux-ui`, `agente-database`, `agente-dev-back` |
| **Otimização de queries, índices, migration ou backup** | `agente-database` → `agente-review` (+ `agente-devsecops` se impactar Compose/Cloud) | `agente-po`, `agente-ux-ui`, `agente-dev-front`, `agente-doc` |
| **Otimização de memória, RAG ou consumo de tokens** | `agente-knowledge-rag` (+ `agente-database`/`agente-devsecops` se alterar `pgvector`) | `agente-po`, `agente-ux-ui`, `agente-dev-back`, `agente-dev-front`, `agente-qa` |
| **Ajuste de pipeline, Docker, segurança ou Terraform** | `agente-devsecops` → `agente-review` (se houver script/código) | `agente-po`, `agente-arquiteto`, `agente-ux-ui`, `agente-dev-back`, `agente-dev-front`, `agente-qa` |
| **Auditoria de vulnerabilidades, dependências ou EOL** | `agente-tech-health` → `agente-po` (priorização via `ADVISORY`) → agentes de execução se aprovado | `agente-ux-ui`, `agente-doc` (até atualização real) |
| **Auditoria de release, changelog, SemVer ou conformidade** | `agente-governance` (+ `agente-doc` se houver lacuna documental) | `agente-po`, `agente-database`, `agente-ux-ui`, `agente-dev-back`, `agente-dev-front`, `agente-qa` |
| **Benchmarks, testes de carga ou investigação de gargalos** | `agente-performance` → `ADVISORY` ao dono do gargalo (`agente-database`/`agente-dev-*`/`agente-ux-ui`/`agente-devsecops`) | `agente-po`, `agente-doc` (até validação antes/depois) |
| **Atualização exclusivamente documental publicada** | `agente-doc` (ou `agente-arquiteto` para C4/ADRs) | `agente-database`, `agente-dev-back`, `agente-dev-front`, `agente-qa`, `agente-devsecops` |

## 2. Contexto Mínimo e Ciclo de Vida da Memória de Tarefa (Nível 3)

1. Antes de delegar, criar a Memória Nível 3 em `docs/memory/tasks/active/` com `.agents/skills/agente-knowledge-rag/scripts/memory-manager.ps1 -Action create`.
2. Usar `.agents/skills/agente-knowledge-rag/scripts/retrieve-context.ps1` (RAG local) para localizar **apenas** os trechos e arquivos exatos a incluir em **Arquivos Relevantes** e **Resumo das Decisões Anteriores**.
3. Não colar históricos completos ou documentos extensos no handoff — referenciar caminhos e linhas.
4. Ao concluir a tarefa:
   - Se tiver valor histórico de auditoria → `memory-manager.ps1 -Action archive -TaskId ...`
   - Se for tarefa efêmera/corriqueira → `memory-manager.ps1 -Action discard -TaskId ...`
   - Registrar decisões estruturais ou marcos em `docs/memory/decisions-log.md`.

## 3. Regras de Sequenciamento e Paralelismo Seguro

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
