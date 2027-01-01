# ADR-004: Comunicação Interna e Integrações via Eventos Transacionais (Spring Modulith) e `RestClient`

- **Status:** Proposto
- **Data:** 2026-12-31
- **Contexto Relacionado:** [Especificação Técnica](../specifications/especificacao-arquitetura-pedidos.md) · [Diagrama de Sequência](../diagrams/sequence/pedido-sequence.md)

---

## Contexto

Ao criar ou atualizar um pedido, efeitos colaterais como iniciação de pagamento e envio de notificações podem depender de sistemas externos sujeitos a latência elevada ou indisponibilidade temporária. Executar chamadas HTTP externas diretamente dentro da transação do PostgreSQL provoca bloqueios prolongados, esgotamento do pool de conexões (HikariCP) e risco de inconsistência entre o banco e o sistema externo.

---

## Decisão

1. Desacoplar a reação de módulos secundários (`payments`, `notifications`) através de **eventos de domínio transacionais** usando o **Event Publication Registry** do **Spring Modulith** (`spring-modulith-starter-jdbc` persistido na tabela `event_publication` do PostgreSQL).
2. Executar a publicação do evento **na mesma transação ACID** que persiste a alteração do pedido, processando os listeners de integração externa de forma **assíncrona após o commit**.
3. Realizar chamadas HTTP de saída para sistemas externos usando o **`RestClient.Builder`** autoconfigurado do Spring Boot, com timeouts explícitos e certificados TLS configurados via `HttpClientSettings` e `SslBundles`.

---

## Justificativa

- O *Event Publication Registry* do Spring Modulith implementa o padrão **Transactional Outbox** de forma nativa no PostgreSQL, garantindo que nenhum evento seja perdido em caso de falha da aplicação após o commit do pedido.
- Mantém as transações no banco de dados curtas e previsíveis, evitando que a latência de um gateway externo trave conexões do HikariCP ou degrade o endpoint principal de criação de pedidos.
- Prepara o domínio para externalização futura de eventos para um broker de mensageria (como Kafka ou RabbitMQ) sem alterar a lógica de negócio do módulo `orders`.

---

## Alternativas Consideradas

### Alternativa A: Chamadas síncronas diretas a serviços externos dentro da transação de criação do pedido
- **Descrição:** dentro do `OrderService`, salvar o pedido e invocar diretamente o gateway de pagamento e o serviço de notificação antes de concluir a transação.
- **Motivo da não adoção:** acopla disponibilidade e latência da API de pedidos a dependências externas, retém conexões do banco durante I/O de rede e cria risco de inconsistência em caso de timeout após cobrança.

### Alternativa B: Introduzir um broker de mensageria externo (Kafka / RabbitMQ) desde o primeiro dia
- **Descrição:** provisionar infraestrutura de mensageria dedicada na fase inicial do projeto.
- **Motivo da não adoção:** adiciona componentes operacionais extras (cluster, monitoramento, DLQ externa, segurança do broker) antes da validação de requisitos de volume e integrações assíncronas entre múltiplos sistemas.

---

## Vantagens e Desvantagens

### Vantagens
- Confiabilidade na entrega de eventos internos (*at-least-once*) sem precisar de broker externo na fase inicial.
- Isolamento de falhas de dependências externas em relação ao fluxo transacional principal.
- Transações curtas no PostgreSQL e melhor resiliência sob carga.
- Evolução facilitada para mensageria distribuída no futuro (o Spring Modulith suporta externalização de eventos).

### Desvantagens
- Introduz consistência eventual entre o estado `CREATED` do pedido e resultados assíncronos (como confirmação de pagamento e notificação), exigindo que a experiência do cliente reflita esses estados.
- Listeners precisam ser **idempotentes**, pois eventos podem ser reprocessados em caso de falha parcial.
- Necessita rotina de monitoramento e limpeza/arquivamento de registros concluídos na tabela `event_publication`.

---

## Consequências

- Os consumidores de eventos (`payments`, `notifications`) devem ser projetados para serem **idempotentes** e suportar reenvio/resubmissão de eventos incompletos.
- O `RestClient` deve sempre ser configurado com timeouts explícitos (`connect` e `read`), tratamento de erros HTTP e observabilidade (métricas e tracing distribuído).
- Caso um requisito futuro exija resposta síncrona imediata de autorização de pagamento no mesmo request HTTP de criação do pedido, o fluxo deverá ser revisto preservando a regra de não manter transação aberta no PostgreSQL durante a chamada externa.
