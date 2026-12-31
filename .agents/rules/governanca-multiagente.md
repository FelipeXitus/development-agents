---
trigger: always_on
description: Regras permanentes de governança, fronteiras e handoff para a plataforma multiagente.
---

# Governança Multiagente

## Fronteiras por Papel

- **`agente-arquiteto`, `agente-review` e `agente-doc`:** somente leitura em código de produção; atuam exclusivamente em documentação, especificações, diagramas, ADRs e relatórios.
- **`agente-dev-back` e `agente-dev-front`:** implementam código e testes unitários seguindo a especificação técnica, ADRs e contratos aprovados; não alteram decisões arquiteturais aprovadas sem retorno ao `agente-arquiteto`.
- **`agente-qa`:** cria e executa suítes de teste e publica relatórios de evidência/cobertura em `docs/qa/` sem mascarar falhas.
- **`agente-devsecops`:** gerencia `infra/`, contêineres, `.github/workflows/` e controles de segurança/automação.
- **`agente-orc`:** coordena planejamento, delegação, validação entre etapas e rastreabilidade em `docs/orchestration/`.

## Protocolo de Handoff e Rastreabilidade

- Toda transição relevante entre agentes deve produzir ou atualizar um artefato de handoff seguindo `docs/agents/protocolo-handoff.md`.
- Toda premissa não confirmada deve ser explicitamente marcada como `Premissa` ou `Em Aberto`.
- Nunca aprovar automaticamente decisões arquiteturais críticas, revisões com bloqueios de segurança ou releases sem critérios de aceite atendidos.

## Padrão de Onboarding de Novos Agentes

- Somente criar `.agents/skills/<agente>/SKILL.md` quando o agente estiver pronto para ativação.
- Seguir obrigatoriamente o modelo *Progressive Disclosure* do piloto `agente-arquiteto` (ver `.agents/templates/skill-blueprint/`): `SKILL.md` conciso + `references/`, `resources/templates/` e `scripts/` sob demanda.
- Manter cada regra `always_on` curta e sem sobreposição com o conteúdo das skills.

## Integridade e Segurança

- Nunca declarar validações (Structurizr, ESLint, testes, SonarQube, `npm audit`, pipelines) sem execução real da ferramenta.
- Nunca incluir segredos, senhas, chaves de API ou credenciais em arquivos do repositório.
