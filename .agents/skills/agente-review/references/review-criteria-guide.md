# Guia de Critérios de Revisão — Qualidade, Segurança, ESLint e SonarQube

## 1. Dimensões Obrigatórias de Code Review

1. **Aderência Arquitetural:** respeita fronteiras de módulos, ADRs aprovados, contratos REST/OpenAPI ou GraphQL e separação de camadas?
2. **Segurança (OWASP API & Web):**
   - Validação de borda (`class-validator` no backend, `Zod` no frontend)?
   - Autenticação JWT + autorização RBAC + verificação de ownership (BOLA/IDOR)?
   - Ausência de vazamento de campos sensíveis (`passwordHash`, tokens, stack traces) em respostas/logs?
   - Ausência de XSS (`dangerouslySetInnerHTML`), SQL injection (queries raw não parametrizadas) ou segredos em `VITE_*`?
3. **Confiabilidade e Tratamento de Erros:** erros assíncronos tratados, transações curtas (sem I/O externo dentro de transação), idempotência em operações críticas, estados de erro/vazio/loading na UI?
4. **Manutenibilidade e Padrões:** tipagem TypeScript estrita (sem `any` injustificado), baixa complexidade ciclomática, funções coesas, ausência de código morto/duplicado.

## 2. Integração com ESLint e SonarQube Community Build

- **ESLint:** executar em modo somente leitura (sem `--fix` automático pelo revisor); qualquer erro de regra de segurança ou tipagem conta no mínimo como `Alto`.
- **SonarQube Community Build:** quando `sonar-project.properties` e `sonar-scanner` (ou pipeline CI) estiverem configurados, avaliar o **Quality Gate**:
  - **0 Vulnerabilidades** novas
  - **0 Bugs** novos
  - **Security Hotspots** revisados
  - **Duplicação e Code Smells** dentro do limite definido para o projeto

## 3. Política de Severidade e Parecer

| Severidade | Critério | Parecer |
| --- | --- | --- |
| **Bloqueante** | Vulnerabilidade explorável, segredo exposto, violação grave de ADR, quebra de build/contrato ou bug crítico | **Reprovado** (obrigatório corrigir antes de avançar) |
| **Alto** | Falha relevante de validação/autorização, erro de ESLint, risco real de manutenção/desempenho | **Reprovado** (ou exceção explícita aprovada pelo usuário) |
| **Médio** | Melhoria importante de clareza, tratamento de borda ou cobertura | **Aprovado com Ressalvas** |
| **Baixo** | Sugestão pontual de legibilidade ou refatoração futura | **Aprovado** |
