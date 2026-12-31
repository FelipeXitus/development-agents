# ADR-002: Persistência em PostgreSQL, Controle de Concorrência e Migrações com Flyway

- **Status:** Proposto
- **Data:** 2026-12-31
- **Contexto Relacionado:** [Especificação Técnica](../specifications/especificacao-arquitetura-pedidos.md) · [Modelo C4](../diagrams/c4/workspace.dsl)

---

## Contexto

O sistema exige armazenamento relacional confiável em **PostgreSQL** para dados críticos de pedidos, itens, histórico de transições, chaves de idempotência e registros de publicação de eventos. É necessário definir a estratégia de versionamento de schema, isolamento de dados por módulo e controle de concorrência para atualizações simultâneas.

---

## Decisão

1. Utilizar **PostgreSQL** como banco relacional primário com propriedade lógica de tabelas/schemas por módulo.
2. Gerenciar 100% das alterações de schema via **Flyway** (`spring-boot-starter-flyway` + `flyway-database-postgresql`), desabilitando geração automática de DDL pelo Hibernate (`spring.jpa.hibernate.ddl-auto=validate` em ambientes controlados / `none` em produção) e não misturando scripts `schema.sql`/`data.sql`.
3. Adotar **locking otimista (`@Version`)** no agregado `Order` e reservar **locking pessimista em nível de linha (`SELECT ... FOR UPDATE`)** apenas para transações curtas com alta disputa de saldo/recurso (ex.: baixa de estoque, caso interna).

---

## Justificativa

- A documentação oficial do Spring Boot recomenda explicitamente o uso exclusivo de ferramentas de migração de alto nível (como Flyway ou Liquibase) e alerta contra misturar `schema.sql`/`data.sql` com essas ferramentas.
- O modelo **MVCC** do PostgreSQL garante que leituras não bloqueiem escritas nem escritas bloqueiem leituras, proporcionando bom desempenho sob acesso concorrente sem sacrificar garantias ACID.
- Migrações SQL versionadas em Flyway tornam a evolução do banco auditável, determinística e reproduzível entre ambientes de desenvolvimento, testes (ex.: Testcontainers) e produção.

---

## Alternativas Consideradas

### Alternativa A: Liquibase para migrações de banco
- **Descrição:** ferramenta madura com suporte a changelogs em YAML, XML, JSON e SQL e recursos avançados de rollback corporativo.
- **Motivo da não adoção inicial:** Flyway oferece menor verbosidade e aderência direta a SQL nativo do PostgreSQL, privilegiando simplicidade. Liquibase permanece alternativa viável caso haja exigência corporativa de governança multi-SGBD ou changelogs declarativos em YAML/XML.

### Alternativa B: DDL gerenciado automaticamente pelo Hibernate (`ddl-auto=update`)
- **Descrição:** deixar o provedor JPA criar/alterar tabelas automaticamente na subida da aplicação.
- **Motivo da não adoção:** inadequado para produção por não oferecer controle seguro de alterações destrutivas, índices customizados do PostgreSQL, constraints complexas e histórico auditável de migrações.

### Alternativa C: Bancos físicos separados por módulo desde o início
- **Descrição:** provisionar uma instância/database PostgreSQL por módulo.
- **Motivo da não adoção:** elimina o benefício de transações ACID simples no núcleo inicial e aumenta o custo operacional antes de haver necessidade de microsserviços.

---

## Vantagens e Desvantagens

### Vantagens
- Evolução de schema controlada, auditável e reproduzível em CI/CD.
- Integridade referencial forte (PKs, FKs, `UNIQUE` para idempotência, `CHECK` constraints) e transações ACID.
- Alta concorrência de leitura/escrita via MVCC e prevenção de *lost updates* via `@Version`.

### Desvantagens
- Requer atenção no planejamento de migrações compatíveis com deploy sem indisponibilidade (*expand-and-contract* para alterações de colunas/tabelas).
- Isolamento entre módulos no mesmo banco depende de convenção e revisão (ou schemas/permissões separadas) para evitar acoplamento via SQL direto.

---

## Consequências

- Todos os scripts DDL deverão residir em `classpath:db/migration` seguindo o padrão `V<VERSION>__<DESCRIPTION>.sql`.
- As tabelas de `order_items` deverão persistir *snapshot* de preço e descrição no momento do pedido, evitando alteração retroativa quando o catálogo mudar.
- A tabela `event_publication` do Spring Modulith será criada e versionada explicitamente via migração Flyway (com `spring.modulith.events.jdbc.schema-initialization.enabled=false`).
- A estratégia de particionamento temporal e réplicas de leitura será reavaliada assim que os requisitos de volume e retenção forem definidos.
