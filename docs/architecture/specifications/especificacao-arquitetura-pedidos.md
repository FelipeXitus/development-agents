# Especificação Técnica de Arquitetura — Sistema de Gerenciamento de Pedidos

- **Status:** Proposta Inicial (Draft — sujeita a validação de requisitos de negócio e RNFs)
- **Data:** 2026-12-31
- **Autor:** Agente Arquiteto
- **Stack Definida:** Java, Spring Boot, PostgreSQL, API REST

---

## 1. Contexto e Análise do Estado Atual

### 1.1 Inspeção do Workspace (Serena)
A análise do repositório atual (`development-agents`) via **Serena** confirmou que:
- **Não há código-fonte de produção** (nenhum arquivo `.java`, `pom.xml`, `build.gradle`, migração `.sql` ou manifesto de dependências).
- O projeto trata-se de um cenário **greenfield** (definição arquitetural inicial).
- Existe apenas documentação de governança de agentes (`.agents/rules/arquitetura.md`, `.agents/skills/agente-arquiteto/SKILL.md`) e um diagrama de exemplo genérico (`docs/architecture/diagrams/fluxo-requisicao.md`), que não representa um sistema implementado.

### 1.2 Referências Técnicas Validadas (Context7)
As decisões desta especificação foram fundamentadas na documentação oficial consultada via **Context7**:
- **Spring Boot (`/websites/spring_io_spring-boot`):** estrutura de pacotes por domínio (*package-by-feature*), injeção por construtor, `@SpringBootApplication`, respostas de erro RFC 9457 (*Problem Details*), `@ControllerAdvice`, `RestClient` com `HttpClientSettings` e `SslBundles`, Spring Security com `SecurityFilterChain`, Actuator com probes `/actuator/health/liveness` e `/actuator/health/readiness`, *graceful shutdown* e migrações versionadas com Flyway (`spring-boot-starter-flyway` + `flyway-database-postgresql`).
- **PostgreSQL (`/websites/postgresql`):** modelo MVCC (*Multiversion Concurrency Control*), níveis de isolamento (`READ COMMITTED`, `REPEATABLE READ`, `SERIALIZABLE` com SSI) e bloqueio explícito em nível de linha (`SELECT ... FOR UPDATE`, `FOR NO KEY UPDATE`, `FOR SHARE`).
- **Spring Modulith (`/spring-projects/spring-modulith`):** verificação automatizada de fronteiras entre módulos (`ApplicationModules.of(...).verify()`) e *Event Publication Registry* transacional sobre JDBC/PostgreSQL (`event_publication`).

---

## 2. Escopo, Premissas e Requisitos

> **Aviso de governança:** Como apenas o domínio geral (*Sistema de Gerenciamento de Pedidos*) e a stack base foram informados até o momento, os módulos e fluxos abaixo representam uma **proposta inicial baseada em premissas explícitas**, não requisitos fechados.

### 2.1 Objetivos de Negócio (Premissas Iniciais)
- Permitir o ciclo completo de criação, consulta, atualização de status e cancelamento de pedidos via API REST.
- Garantir integridade transacional dos dados de pedidos, itens e histórico de estados.
- Oferecer base evolutiva, segura e observável para futuras integrações externas (ex.: pagamento, estoque e notificações).

### 2.2 Requisitos Funcionais Assumidos (a confirmar com stakeholders)
- **RF-01 (Premissa):** Criar pedidos associados a um cliente e a uma lista de itens/produtos.
- **RF-02 (Premissa):** Consultar pedidos por identificador e listar pedidos com paginação e filtros (cliente, status, período).
- **RF-03 (Premissa):** Gerenciar transições válidas de estado do pedido (ex.: `CREATED` → `CONFIRMED` → `PAID` → `SHIPPED` → `DELIVERED` ou `CANCELLED`).
- **RF-04 (Premissa):** Garantir idempotência na criação e em operações críticas de pedidos para evitar duplicidade em retentativas de rede.
- **RF-05 (Premissa):** Integrar-se de forma desacoplada a provedores externos de pagamento e notificação (caso pertençam ao escopo do sistema).

### 2.3 Requisitos Não Funcionais a Esclarecer (Pendências Críticas)

| Categoria | Questão em Aberto | Impacto Arquitetural |
| --- | --- | --- |
| **Volume e Carga** | Quantos pedidos/dia, pico de requisições por segundo (RPS) e eventos sazonais (ex.: Black Friday)? | Dimensionamento de instâncias, pool HikariCP, estratégia de cache, particionamento e réplicas de leitura no PostgreSQL. |
| **Latência** | Qual o SLA de tempo de resposta (P95 / P99) para criação e consulta de pedidos? | Definição de operações síncronas vs. assíncronas, índices e uso de projeções/read models. |
| **Disponibilidade e DR** | Qual o SLA de disponibilidade (ex.: 99,9%), RPO e RTO esperados? | Topologia multi-AZ, réplica standby síncrona/assíncrona do PostgreSQL e política de backup/PITR. |
| **Consistência de Estoque** | O controle de estoque pertence a este sistema ou é externo? Exige reserva imediata (pessimista/otimista) ou eventual? | Uso de locking em linha (`FOR UPDATE`), versionamento otimista (`@Version`) ou reserva assíncrona com compensação. |
| **Segurança e Compliance** | Qual o modelo de autenticação/autorização (OAuth2/OIDC, JWT, API Keys)? Há requisitos de LGPD ou PCI-DSS? | Integração com Identity Provider, mascaramento/criptografia de dados pessoais, tokenização de pagamento e trilha de auditoria. |
| **Integrações Externas** | Quais sistemas externos existirão (gateway de pagamento, ERP, frete, mensageria)? Síncronos (REST/webhooks) ou assíncronos (broker)? | Configuração de `RestClient`, resiliência (timeouts/retries/circuit breaker), webhooks assinados ou adoção futura de broker (ex.: Kafka/RabbitMQ). |
| **Retenção e Auditoria** | Por quanto tempo pedidos e histórico de transições devem ficar retidos? Há exigência fiscal/auditoria imutável? | Particionamento temporal de tabelas no PostgreSQL, arquivamento frio e log de auditoria. |
| **Ambiente e Operação** | O deploy será em Kubernetes, PaaS ou VMs? Qual o tamanho e estrutura do time de desenvolvimento? | Configuração de probes (`/livez`, `/readyz`), observabilidade (OpenTelemetry/Prometheus) e ritmo de evolução modular. |
| **Versão da Stack** | Qual versão exata de Java (ex.: Java 21 LTS ou 25 LTS) e Spring Boot (ex.: 3.x ou 4.x) será adotada? | Uso de Virtual Threads, recursos de linguagem e compatibilidade de starters. |

---

## 3. Comparação de Estilos Arquiteturais: Monólito Modular vs. Microsserviços

| Critério | Monólito Modular (Spring Boot + Spring Modulith) | Microsserviços |
| --- | --- | --- |
| **Simplicidade Operacional** | **Alta.** Um único artefato implantável, um pipeline CI/CD e um banco PostgreSQL inicialmente. | **Baixa.** Múltiplos deploys, service discovery, API Gateway, malha de rede e orquestração distribuída. |
| **Consistência Transacional** | **ACID nativo** no PostgreSQL dentro da mesma transação (com apoio de *Event Publication Registry* para desacoplamento interno). | **Consistência eventual** entre serviços; exige Sagas, Outbox distribuído e compensações complexas. |
| **Fronteiras de Domínio** | Garantidas em tempo de compilação/teste com **Spring Modulith** (`ApplicationModules.verify()`). | Garantidas fisicamente por processo/rede, porém com alto custo de refatoração de fronteiras mal definidas no início. |
| **Latência de Comunicação** | Chamadas em memória (sub-milissegundo) e eventos transacionais locais. | Chamadas de rede (HTTP/gRPC/Broker), serialização e maior superfície de falhas parciais. |
| **Escalabilidade** | Escala horizontalmente a aplicação inteira (stateless) + escalonamento/réplicas do PostgreSQL. | Escala granular e independente por serviço conforme perfil de carga específico. |
| **Autonomia de Times** | Ideal para times pequenos ou médios (1 a ~3 squads) com domínio ainda em descoberta. | Justifica-se com múltiplos times independentes, cadências de release distintas e maturidade DevOps/SRE. |
| **Custo de Infraestrutura e Desenvolvimento** | **Menor** custo inicial e menor *time-to-market*. | **Maior** custo de infraestrutura, observabilidade distribuída e manutenção. |
| **Evolução Futura** | Permite **extração incremental** de módulos bem isolados para microsserviços quando houver driver real. | Reverter microsserviços prematuros para um monólito é caro e arriscado. |

### 3.1 Recomendação Arquitetural
Recomenda-se iniciar com uma **Arquitetura Monolítica Modular** em **Java + Spring Boot + Spring Modulith + PostgreSQL**, documentada em detalhes no [ADR-001](../adr/ADR-001-estilo-arquitetural-monolito-modular.md).

**Justificativa:**
1. Alinha-se diretamente aos princípios arquiteturais definidos no projeto: **priorizar simplicidade**, **aplicar separação de responsabilidades**, **evitar complexidade desnecessária** e **projetar para evolução**.
2. Em um projeto *greenfield* com requisitos e fronteiras de negócio ainda em consolidação, microsserviços prematuros introduzem alto custo operacional e risco de fronteiras incorretas (*distributed monolith*).
3. A combinação de **package-by-feature** (recomendada pela documentação oficial do Spring Boot) com **Spring Modulith** preserva fronteiras explícitas, desacoplamento via eventos transacionais e um caminho seguro de extração futura caso surja necessidade comprovada de escala ou autonomia independente.

---

## 4. Arquitetura Proposta

### 4.1 Visão Lógica e Módulos de Domínio (*Package-by-Feature*)
Seguindo a recomendação oficial do Spring Boot de posicionar a classe `@SpringBootApplication` na raiz e organizar subpacotes por domínio funcional, propõe-se a seguinte decomposição lógica:

```text
com.empresa.pedidos
├── PedidosApplication.java          (@SpringBootApplication)
├── orders/                          (Core: ciclo de vida, regras e histórico de pedidos)
│   ├── api/                         (Controllers REST, DTOs de request/response)
│   ├── internal/                    (Serviços internos, entidades JPA, repositórios)
│   └── events/                      (Eventos públicos do módulo, ex.: OrderCreatedEvent)
├── customers/                       (Cadastro/referência de clientes)
├── catalog/                         (Catálogo de produtos e preços)
├── inventory/                       (Controle e reserva de estoque — se interno ao sistema)
├── payments/                        (Orquestração/integração com gateway de pagamento)
├── notifications/                   (Disparo assíncrono de notificações ao cliente)
└── shared/                          (Infraestrutura transversal: ProblemDetail, segurança, observabilidade)
```

**Regras de acoplamento entre módulos:**
- Nenhum módulo acessa diretamente classes dentro do pacote `internal/` de outro módulo (verificado automaticamente em testes de CI com `ApplicationModules.of(PedidosApplication.class).verify()`).
- Nenhum módulo realiza consultas SQL/JPA diretas em tabelas pertencentes a outro módulo (cada módulo possui propriedade lógica de suas tabelas ou schema no PostgreSQL).
- A comunicação entre módulos ocorre via **interfaces públicas de aplicação** (para consultas/operações síncronas estritamente necessárias) ou via **eventos de domínio transacionais** gerenciados pelo *Event Publication Registry* do Spring Modulith (ex.: `OrderCreatedEvent` → `payments` / `notifications`).

### 4.2 Design da API REST
- **Estilo e Versionamento:** REST sobre HTTPS com recursos substantivos no plural e versionamento explícito na URI (`/api/v1/orders`, `/api/v1/orders/{orderId}`).
- **Contratos Desacoplados:** uso estrito de DTOs dedicados (ex.: Java `record`) na borda REST, nunca expondo entidades JPA diretamente.
- **Validação de Entrada:** validação declarativa na borda com Bean Validation (`@Valid`) antes de atingir a camada de serviço.
- **Tratamento Padronizado de Erros (RFC 9457):** habilitar `spring.mvc.problemdetails.enabled=true` e centralizar mapeamento de exceções de negócio em `@ControllerAdvice` estendendo `ResponseEntityExceptionHandler` ([ADR-003](../adr/ADR-003-padrao-api-rest-rfc9457-e-idempotencia.md)).
- **Idempotência:** suportar cabeçalho `Idempotency-Key` em operações de criação (`POST /api/v1/orders`) e transições críticas, persistindo a chave de idempotência com índice único no PostgreSQL.
- **Paginação e Filtros:** listagens sempre paginadas com limite máximo configurável para prevenir sobrecarga de memória e banco.
- **Documentação Viva:** contrato OpenAPI 3 gerado/validado continuamente.

### 4.3 Persistência e Estratégia de Dados (PostgreSQL)
- **Propriedade Lógica por Módulo:** tabelas prefixadas ou separadas por *schema* lógico por módulo no PostgreSQL (ex.: `orders`, `order_items`, `order_status_history`, `idempotency_keys`, `event_publication`).
- **Migrações Versionadas:** gerenciar 100% do DDL com **Flyway** (`spring-boot-starter-flyway` + `flyway-database-postgresql`), mantendo `spring.jpa.hibernate.ddl-auto=validate` (ou `none` em produção) e evitando `schema.sql`/`data.sql` junto ao Flyway, conforme recomendação oficial do Spring Boot ([ADR-002](../adr/ADR-002-persistencia-postgresql-e-migracoes-flyway.md)).
- **Concorrência e Integridade:**
  - Aproveitar o modelo **MVCC** do PostgreSQL para que leituras não bloqueiem escritas.
  - Utilizar **locking otimista (`@Version`)** no agregado `Order` para prevenir *lost updates* em alterações concorrentes de status.
  - Para operações críticas de disputa de recurso (ex.: baixa/reserva de saldo de estoque), aplicar bloqueio explícito em nível de linha (`SELECT ... FOR UPDATE`) dentro de transações curtas ou estratégia definida após esclarecimento dos RNFs.
  - Preservar *snapshot* de preço/descrição do item no momento da compra em `order_items` para garantir imutabilidade histórica do pedido.
- **Pool de Conexões:** dimensionamento explícito do HikariCP alinhado ao limite de conexões do PostgreSQL e número de réplicas da aplicação.

### 4.4 Integrações Externas
- Utilizar o **`RestClient.Builder`** autoconfigurado do Spring Boot injetado via construtor nos serviços integradores (`payments`, `notifications`).
- Configurar timeouts explícitos de conexão/leitura e TLS gerenciado via `HttpClientSettings`, `ClientHttpRequestFactoryBuilder.detect()` e `SslBundles`.
- Isolar chamadas externas fora de transações abertas no PostgreSQL sempre que possível: persistir o pedido + registrar evento na tabela `event_publication` na mesma transação local, e executar a chamada externa de forma assíncrona com retentativa controlada ([ADR-004](../adr/ADR-004-comunicacao-interna-eventos-transacionais-spring-modulith.md)).

### 4.5 Segurança (*Security by Design*)
- **Transporte:** TLS obrigatório em trânsito (HTTPS externo e TLS na conexão com o PostgreSQL).
- **Autenticação e Autorização:** Spring Security configurado declarativamente via `SecurityFilterChain` (estateless para API REST, recomendado OAuth2 Resource Server / JWT — pendente confirmação de Identity Provider).
- **Autorização em Nível de Recurso:** validar que o cliente autenticado só acessa/cancela os próprios pedidos (ou possui papel de operador/admin).
- **Proteção do Actuator:** manter o padrão seguro do Spring Boot (expor apenas o estritamente necessário), separar porta de management (`management.server.port`) ou restringir via `SecurityFilterChain` com `EndpointRequest.toAnyEndpoint()` e isolamento de rede.
- **Segredos:** nenhuma credencial em código ou repositório; injeção via cofre de segredos / variáveis de ambiente.

### 4.6 Observabilidade e Operação em Produção
- **Logs Estruturados:** logs em JSON com `traceId`, `spanId`, `orderId` e mascaramento de dados sensíveis (PII/LGPD).
- **Métricas e Tracing:** Micrometer + exposição de métricas (ex.: Prometheus/OTLP) com métricas técnicas (latência HTTP, pool HikariCP, erros 4xx/5xx) e métricas de negócio (pedidos criados, taxa de falha de pagamento, eventos pendentes no `event_publication`).
- **Health Probes:** habilitar `/actuator/health/liveness` e `/actuator/health/readiness` (ou `/livez` e `/readyz` via `management.endpoint.health.probes.add-additional-paths=true` quando aplicável).
- **Graceful Shutdown:** configurar `spring.lifecycle.timeout-per-shutdown-phase` (ex.: `20s`) para drenagem segura de requisições em andamento durante deploys/escala.

### 4.7 Escalabilidade e Caminho de Evolução
1. **Fase 1 (Inicial):** aplicação stateless com múltiplas réplicas horizontais atrás de Load Balancer + PostgreSQL com índices otimizados e pool dimensionado.
2. **Fase 2 (Crescimento de Leitura/Carga):** adicionar réplicas de leitura no PostgreSQL para consultas/relatórios, cache seletivo (ex.: catálogo) e particionamento temporal de pedidos antigos.
3. **Fase 3 (Extração Seletiva — somente se justificada):** extrair módulos com perfil de carga ou time distinto (ex.: `payments` ou `notifications`) para microsserviços independentes, reutilizando os eventos de domínio já estabelecidos via Spring Modulith + broker de mensageria.

---

## 5. Riscos Técnicos e Mitigações

| ID | Risco | Probabilidade | Impacto | Mitigação Proposta |
| --- | --- | --- | --- | --- |
| **R-01** | **Degradação do monólito modular em monólito acoplado (*Big Ball of Mud*)** | Média | Alto | Verificação automatizada de fronteiras em CI com `ApplicationModules.verify()` (Spring Modulith) e revisão arquitetural de schemas/tabelas. |
| **R-02** | **Condições de corrida (*race conditions*) em estoque ou alteração concorrente de pedido** | Alta | Alto | Locking otimista (`@Version`) em pedidos, `SELECT ... FOR UPDATE` em transações curtas onde houver disputa de saldo, e definição explícita da máquina de estados. |
| **R-03** | **Criação duplicada de pedidos por retentativas do cliente/rede** | Alta | Alto | Suporte obrigatório a `Idempotency-Key` com restrição `UNIQUE` no PostgreSQL e retorno consistente da resposta original. |
| **R-04** | **Transações longas no PostgreSQL ao chamar gateways externos** | Média | Alto | Nunca executar chamadas HTTP externas dentro de `@Transactional` do banco; usar *Event Publication Registry* transacional (padrão Outbox interno) + processamento assíncrono com timeouts explícitos no `RestClient`. |
| **R-05** | **Subdimensionamento ou ausência de requisitos não funcionais críticos** | Alta | Alto | Validar a tabela de RNFs em aberto (Seção 2.3) com stakeholders antes de iniciar a implementação e rodar testes de carga antecipados. |
| **R-06** | **Exposição acidental de endpoints administrativos ou dados sensíveis** | Média | Alto | Exposição mínima do Actuator, `SecurityFilterChain` segregado, isolamento de porta de gestão e política de mascaramento de PII nos logs. |
| **R-07** | **Crescimento descontrolado da tabela de pedidos e `event_publication`** | Média | Médio | Índices compostos orientados às consultas reais, limpeza/arquivamento periódico de eventos concluídos e planejamento de particionamento temporal. |

---

## 6. Estrutura dos Entregáveis e Rastreabilidade

- **Especificação Técnica:** [especificacao-arquitetura-pedidos.md](./especificacao-arquitetura-pedidos.md)
- **Modelo C4 (Structurizr DSL):** [workspace.dsl](../diagrams/c4/workspace.dsl)
- **Diagramas de Fluxo e Estado (Mermaid):** [diagramas-mermaid-pedidos.md](../diagrams/diagramas-mermaid-pedidos.md)
- **Architecture Decision Records (ADRs):**
  - [ADR-001: Estilo Arquitetural — Monólito Modular](../adr/ADR-001-estilo-arquitetural-monolito-modular.md)
  - [ADR-002: Persistência em PostgreSQL e Migrações com Flyway](../adr/ADR-002-persistencia-postgresql-e-migracoes-flyway.md)
  - [ADR-003: Padrão de API REST, Erros RFC 9457 e Idempotência](../adr/ADR-003-padrao-api-rest-rfc9457-e-idempotencia.md)
  - [ADR-004: Comunicação Interna via Eventos Transacionais (Spring Modulith)](../adr/ADR-004-comunicacao-interna-eventos-transacionais-spring-modulith.md)
