# Diagrama de sequência: Criação de pedido

```mermaid
sequenceDiagram
    autonumber

    actor Cliente
    participant API as API REST
    participant Pedido as Serviço de Pedidos
    participant DB as PostgreSQL

    Cliente->>API: POST /pedidos

    API->>Pedido: Criar pedido

    Pedido->>DB: Persistir pedido

    DB-->>Pedido: Pedido salvo

    Pedido-->>API: Pedido criado

    API-->>Cliente: HTTP 201
```