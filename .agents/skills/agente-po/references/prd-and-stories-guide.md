# Guia de PRD, Histórias de Usuário (INVEST), Gherkin e Priorização

## 1. Critérios INVEST para Histórias de Usuário

Toda história `US-NNN` deve buscar:
- **I (Independent):** entregável com o mínimo de acoplamento possível a outras histórias.
- **N (Negotiable):** foca no valor e no comportamento esperado, deixando o desenho técnico para `agente-arquiteto` / `agente-ux-ui`.
- **V (Valuable):** entrega valor observável a uma persona ou stakeholder claro.
- **E (Estimable):** escopo suficientemente claro para permitir decomposição técnica pelo `agente-orc`.
- **S (Small):** fatiada para caber em um ciclo curto de implementação e QA.
- **T (Testable):** critérios de aceite objetivos e verificáveis pelo `agente-qa`.

## 2. Critérios de Aceite em Gherkin (`Dado / Quando / Então`)

Escrever ao menos:
1. **Cenário principal (happy path):** comportamento esperado com dados válidos e permissão adequada.
2. **Cenários de regra de negócio / validação:** entradas inválidas, limites, estados incompatíveis.
3. **Cenários de autorização / segurança funcional:** perfis sem permissão recebendo bloqueio claro.

Exemplo:
```gherkin
Cenário: Bloqueio de cancelamento de pedido já enviado
  Dado que existe um pedido no status "SHIPPED"
  Quando o cliente solicita o cancelamento desse pedido
  Então o sistema rejeita a solicitação informando que pedidos enviados não podem ser cancelados
  E o status do pedido permanece "SHIPPED"
```

## 3. Priorização MoSCoW e Dependências

| Prioridade | Significado | Critério |
| --- | --- | --- |
| **Must** | Obrigatório para a entrega (MVP / release) | Sem este item a entrega não cumpre o objetivo de negócio |
| **Should** | Alta importância, mas com contorno temporário possível | Entra logo após os itens `Must` |
| **Could** | Desejável (ganho incremental de experiência/eficiência) | Entra se houver capacidade sem atrasar a release |
| **Won't (nesta fase)** | Explicitamente fora do escopo atual | Registrado para evitar *scope creep* |

Sempre registrar dependências explícitas (`Depende de: US-001`) para alimentar o grafo de execução do `agente-orc`.
