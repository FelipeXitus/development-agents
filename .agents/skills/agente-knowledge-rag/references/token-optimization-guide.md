# Guia de Orçamento e Otimização de Tokens (`agente-knowledge-rag`)

## 1. Orçamentos-Alvo por Camada de Contexto

Medição determinística de referência: $\text{tokens estimados} \approx \lceil \text{caracteres} / 4 \rceil$.

| Camada | Escopo | Meta Recomendada | Ação se Exceder |
| --- | --- | --- | --- |
| **Camada 0 (`always_on`)** | `AGENTS.md` + `.agents/rules/*.md` | ≤ 3.500 tokens totais | Mover detalhes operacionais para `references/` das skills |
| **Memória Nível 1 (Global)** | `docs/memory/global-memory.md` | ≤ 1.200 tokens (≤ 160 linhas) | Consolidar bullets; mover detalhes para ADRs ou Nível 2 |
| **Memória Nível 2 (Especializada)** | `.agents/skills/<agente>/references/agent-memory.md` | ≤ 500 tokens por agente (≤ 40 linhas) | Extrair procedimentos longos para guias em `references/` |
| **Skill Principal (`SKILL.md`)** | `.agents/skills/<agente>/SKILL.md` | ≤ 1.800 tokens (≤ 150 linhas) | Aplicar *Progressive Disclosure* movendo detalhes para `references/` |
| **Memória Nível 3 (Tarefa)** | `docs/memory/tasks/active/TASK-*.md` | ≤ 800 tokens (≤ 60 linhas) | Manter apenas os 5 campos obrigatórios; arquivar/descartar ao concluir |

## 2. Alavancas de Economia de Tokens

1. **Progressive Disclosure rigoroso:** nunca inflar `always_on` ou `SKILL.md`; carregar guias em `references/` apenas quando a etapa exigir.
2. **Delegação inteligente (`agente-orc`):** acionar o menor subconjunto de agentes necessário evita multiplicar contexto por turnos desnecessários.
3. **Recuperação seletiva (*top-K*):** usar `retrieve-context.ps1` (ou busca híbrida `pgvector`) para injetar 3–5 trechos exatos em vez de ler 10 arquivos completos.
4. **Navegação simbólica (Serena):** ler apenas assinaturas e símbolos afetados em vez de arquivos-fonte inteiros.
5. **Higiene de Nível 3:** manter no máximo 3 tarefas simultâneas em `docs/memory/tasks/active/` e mover tarefas encerradas para `archive/` (ignorado por padrão nas buscas).
