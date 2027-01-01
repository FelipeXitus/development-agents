# ADR-003: Padrão de API REST, Respostas de Erro RFC 9457 e Idempotência

- **Status:** Proposto
- **Data:** 2026-12-31
- **Contexto Relacionado:** [Especificação Técnica](../specifications/especificacao-arquitetura-pedidos.md) · [Diagrama de Sequência](../diagrams/sequence/pedido-sequence.md)

---

## Contexto

O sistema exporá uma API REST em Spring Boot para clientes externos e internos realizarem operações financeiramente e operacionalmente sensíveis (criação, consulta e atualização de pedidos). Em redes distribuídas, retentativas de clientes, timeouts e erros de validação são comuns e exigem contratos previsíveis, seguros e resistentes a duplicação.

---

## Decisão

1. Expor a API REST sob versionamento explícito por URI (`/api/v1/...`), utilizando DTOs dedicados na borda e validação declarativa (`@Valid`).
2. Adotar o padrão **RFC 9457 (*Problem Details for HTTP APIs*)** para respostas de erro, habilitando `spring.mvc.problemdetails.enabled=true` e centralizando o mapeamento de exceções em `@ControllerAdvice` estendendo `ResponseEntityExceptionHandler`.
3. Exigir suporte a **idempotência** via cabeçalho `Idempotency-Key` em operações de criação de pedidos (`POST /api/v1/orders`) e mutações críticas, com persistência de chave única no PostgreSQL.
4. Aplicar paginação obrigatória com limite máximo em todos os endpoints de listagem.

---

## Justificativa

- O Spring Boot possui suporte nativo e documentado ao padrão **RFC 9457 (Problem Details)** no Spring MVC, eliminando formatos proprietários inconsistentes de erro.
- A combinação de `Idempotency-Key` com índice único no PostgreSQL protege o negócio contra pedidos duplicados causados por retentativas de rede, duplo clique ou *retries* de clientes HTTP.
- DTOs dedicados impedem vazamento de estrutura interna do banco (entidades JPA) e previnem vulnerabilidades de *mass assignment*.

---

## Alternativas Consideradas

### Alternativa A: Formato proprietário customizado de erro JSON
- **Descrição:** criar uma estrutura própria (ex.: `{ "erro": "...", "codigo": 123 }`) fora do padrão RFC 9457.
- **Motivo da não adoção:** menor interoperabilidade com clientes, API Gateways e ferramentas OpenAPI, além de duplicar funcionalidade já suportada nativamente pelo Spring Boot.

### Alternativa B: Não implementar chave de idempotência na API (confiar apenas no cliente)
- **Descrição:** tratar cada `POST /api/v1/orders` como uma criação independente.
- **Motivo da não adoção:** alto risco operacional e financeiro de geração de pedidos duplicados em cenários de timeout ou instabilidade de rede.

### Alternativa C: Versionamento por cabeçalho HTTP (`Accept` / Media Type)
- **Descrição:** versionar a API exclusivamente por negociação de conteúdo.
- **Motivo da não adoção inicial:** maior complexidade para testes manuais, roteamento em proxies e consumo por clientes simples; o versionamento por URI (`/api/v1/`) atende ao princípio de simplicidade.

---

## Vantagens e Desvantagens

### Vantagens
- Contratos de erro uniformes, padronizados e legíveis por humanos e máquinas (`type`, `title`, `status`, `detail`, `instance`).
- Proteção efetiva contra duplicidade de pedidos em cenários de falha de rede.
- Evolução controlada do contrato da API sem quebrar consumidores existentes.

### Desvantagens
- Exige tabela adicional (`idempotency_keys`) e política de expiração/limpeza (TTL) para chaves antigas.
- Introduz custo adicional de mapeamento entre DTOs e modelos internos de domínio.

---

## Consequências

- Todos os erros 4xx/5xx serão retornados com `application/problem+json` e nunca exporão *stack traces* ou detalhes internos de SQL ao cliente.
- Deve-se definir junto ao negócio a janela de retenção das chaves de idempotência (ex.: 24h a 7 dias) e o comportamento esperado caso uma mesma `Idempotency-Key` seja reutilizada com payload diferente (recomenda-se retornar `422` ou `409`).
- A especificação OpenAPI 3 deverá documentar o cabeçalho `Idempotency-Key` e os schemas `ProblemDetail`.
