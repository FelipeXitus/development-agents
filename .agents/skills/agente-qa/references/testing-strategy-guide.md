# Guia de Estratégia e Pirâmide de Testes (`agente-qa`)

## 1. Distribuição por Camada da Stack

| Camada | Ferramentas | Escopo Principal | Localização Alvo |
| --- | --- | --- | --- |
| **Backend (Unit / Integração)** | Jest (NestJS TestingModule / Supertest) | Serviços, guards JWT/RBAC, controllers, pipes, validações e persistência | `apps/api/src/**/__tests__/` e `apps/api/test/` |
| **Frontend (Unit / Componente)** | Vitest + React Testing Library + `jest-dom` + MSW | Formulários (Zod/RHF), estados (`loading`/`empty`/`error`), interações acessíveis e contratos HTTP via MSW | `apps/web/src/**/__tests__/` |
| **Contratos e Fluxos de API** | Newman (coleções Postman) | Testes black-box de contrato, códigos HTTP, headers, autenticação JWT/RBAC e payloads | `tests/api/` (coleções + environments sem segredos) |
| **E2E (Jornadas Críticas)** | Playwright | Fluxos ponta a ponta no navegador real (autenticação, criação/consulta/atualização crítica, permissões) | `tests/e2e/` |

## 2. Boas Práticas Obrigatórias

1. **Independência e determinismo:** cada teste deve preparar e limpar seu próprio estado; evitar dependência de ordem de execução ou `sleep` arbitrário (usar *auto-waiting* do Playwright / `findBy*` do RTL).
2. **Testar comportamento, não implementação:** validar respostas HTTP, efeitos observáveis, acessibilidade e estados de UI — não propriedades privadas.
3. **Cobertura útil:** cobrir caminhos felizes, validações de borda, erros de autorização (`401`/`403`), conflitos (`409`) e falhas de dependência/rede (`500`/timeout).
4. **Massa de dados sintética:** nunca usar dados pessoais reais ou credenciais produtivas em fixtures, handlers MSW ou arquivos de environment do Newman.
