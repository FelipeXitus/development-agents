# Checklist de Onboarding de Novo Agente

Use este checklist para promover um agente planejado (`docs/agents/catalogo-agentes.md`) para **Ativo** seguindo o padrão validado no piloto `agente-arquiteto`.

---

## 1. Definição de Escopo e Fronteiras
- [ ] Responsabilidade, entregáveis e stack confirmados em `docs/agents/catalogo-agentes.md`.
- [ ] Fronteiras de escrita (o que pode e o que NÃO pode modificar) explicitadas.
- [ ] Entradas esperadas e contratos de handoff alinhados a `docs/agents/protocolo-handoff.md`.

## 2. Estrutura da Skill (`.agents/skills/<agente>/`)
- [ ] Diretório criado apenas quando a skill estiver pronta para uso (evitar stubs incompletos).
- [ ] `SKILL.md` baseado em `.agents/templates/skill-blueprint/SKILL.template.md` (~100–250 linhas, *Progressive Disclosure*).
- [ ] Frontmatter YAML com `name` (lowercase, hifenizado) e `description` clara com gatilhos de ativação.
- [ ] Subdiretório `references/` criado com `agent-memory.md` (Memória Nível 2 baseada em `agent-memory.template.md`), guias da stack e políticas de MCPs.
- [ ] Aderência às 7 estratégias de otimização (`docs/agents/estrategia-contexto-memoria-rag.md`) verificada (contexto mínimo, especialização, memória Nível 2/3 e scripts determinísticos).
- [ ] Subdiretório `resources/templates/` criado para templates dos entregáveis do agente.
- [ ] Subdiretório `scripts/` criado para validações locais determinísticas (quando aplicável).

## 3. Integração com Ferramentas e Validação Real
- [ ] Pré-requisitos locais verificados (CLIs, runtimes, MCPs, variáveis de ambiente).
- [ ] Comandos de validação testados na prática (sem erros silenciosos e com exit codes confiáveis).
- [ ] Regra de honestidade de validação aplicada (`Validado`, `Falhou`, `Pendente`, `Não aplicável`).

## 4. Governança e Atualização Documental
- [ ] Status do agente atualizado de `Planejado` para `Ativo` em `AGENTS.md` e `docs/agents/catalogo-agentes.md`.
- [ ] Nenhuma regra permanente (`always_on`) duplicada desnecessariamente dentro de `SKILL.md`.
- [ ] Teste piloto executado em uma tarefa real (ou dry-run controlado) validando geração de entregável + handoff.
