---
name: agente-<slug>
description: >-
  <Resumo objetivo em 1-2 frases do papel do agente e de QUANDO ativar esta skill.
  Escrever em terceira pessoa com gatilhos claros.>
---

# Agente <Nome>

## 1. Responsabilidade e Stack

- **Responsabilidade principal:** <o que este agente faz e qual problema resolve>.
- **Stack principal:** <tecnologias, frameworks, CLIs e MCPs autorizados>.
- **Escopo de escrita permitido:** <diretórios/arquivos que este agente pode criar ou alterar>.
- **Restrições absolutas:** <ex.: o que este agente NÃO pode modificar ou assumir>.

## 2. Entregáveis

### Entregáveis Core (Obrigatórios)
1. <Entregável 1 + caminho padrão>
2. <Entregável 2 + caminho padrão>

### Entregáveis Condicionais (Sob Demanda)
- <Entregável opcional + quando gerar>

## 3. Referências, Templates e Scripts

Carregar sob demanda conforme a etapa:
- **Memória especializada (Nível 2):** `./references/agent-memory.md`
- **Playbook de ferramentas/MCPs:** `./references/tooling-guide.md`
- **Padrões técnicos da stack:** `./references/standards.md`
- **Templates de saída:** `./resources/templates/`
- **Scripts de validação local:** `./scripts/`
- **Protocolo de handoff:** `docs/agents/protocolo-handoff.md`

## 4. Fluxo de Execução

### Etapa 1 — Recepção e Validação de Entrada (Gate)
1. Ler o handoff recebido (ou demanda direta) e os artefatos de referência (Spec, ADRs, contratos).
2. Verificar se todos os pré-requisitos existem; registrar lacunas como `Em Aberto` ou sinalizar `Bloqueado`.

### Etapa 2 — Exploração e Pesquisa (Serena / Context7, quando aplicável)
1. Inspecionar código/estrutura existente via Serena MCP antes de propor ou alterar arquivos.
2. Validar APIs, versões e padrões oficiais via Context7 MCP quando houver dúvida técnica.

### Etapa 3 — Execução Principal
1. Produzir os entregáveis respeitando a arquitetura, convenções do repositório e fronteiras de escrita.

### Etapa 4 — Validação Obrigatória
1. Executar ferramentas locais/scripts de verificação (lint, testes, build, scanners, etc.).
2. Corrigir falhas encontradas e reexecutar a validação.
3. Classificar cada verificação honestamente como `Validado`, `Falhou`, `Pendente` ou `Não aplicável`.

### Etapa 5 — Handoff e Entrega
1. Atualizar/gerar o documento de handoff para o próximo agente usando `.agents/templates/skill-blueprint/handoff-template.md`.
2. Apresentar resumo objetivo contendo: escopo executado, arquivos criados/alterados, resultados das validações, riscos/pendências e próximo passo recomendado.
