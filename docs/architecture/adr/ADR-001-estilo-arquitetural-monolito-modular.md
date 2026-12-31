# ADR-001: Adoção de Arquitetura Monolítica Modular com Spring Modulith

- **Status:** Proposto
- **Data:** 2026-12-31
- **Contexto Relacionado:** [Especificação Técnica](../specifications/especificacao-arquitetura-pedidos.md) · [Modelo C4](../diagrams/c4/workspace.dsl)

---

## Contexto

O Sistema de Gerenciamento de Pedidos está sendo projetado do zero (*greenfield*) utilizando Java, Spring Boot, PostgreSQL e API REST. Os requisitos detalhados de volume, número de times, fronteiras definitivas de subdomínios (como estoque, catálogo, pagamentos e notificações) e integrações externas ainda precisam ser refinados junto aos stakeholders.

É necessário escolher um estilo arquitetural inicial que garanta organização limpa, integridade transacional, segurança, observabilidade e capacidade de evolução sem introduzir complexidade operacional prematura.

---

## Decisão

Adotar uma **Arquitetura Monolítica Modular** estruturada por domínio (*package-by-feature*) sobre **Spring Boot**, utilizando **Spring Modulith** para validar automaticamente as fronteiras entre módulos em tempo de teste/CI (`ApplicationModules.of(...).verify()`).

---

## Justificativa

1. **Alinhamento aos princípios do projeto:** prioriza simplicidade, separação de responsabilidades e evita complexidade distribuída desnecessária no estágio inicial.
2. **Descoberta segura de fronteiras:** em projetos *greenfield*, limites entre contextos de negócio evoluem rapidamente; refatorar módulos em um monólito modular tem custo drasticamente menor do que refatorar microsserviços em produção.
3. **Consistência ACID nativa:** operações centrais de pedido, itens, histórico e idempotência executam em transações locais no PostgreSQL sem necessidade inicial de Sagas distribuídas.
4. **Caminho evolutivo preservado:** módulos desacoplados com contratos claros e eventos internos podem ser extraídos futuramente para microsserviços caso surjam drivers objetivos (escala independente, SLAs distintos ou múltiplos times autônomos).

---

## Alternativas Consideradas

### Alternativa A: Arquitetura de Microsserviços desde o início
- **Descrição:** decompor imediatamente o sistema em serviços separados (Pedidos, Clientes, Catálogo, Estoque, Pagamentos, Notificações), cada um com seu próprio banco, pipeline e comunicação via rede/mensageria.
- **Motivo da não adoção:** não há requisitos validados de escala extrema por subdomínio nem evidência de estrutura multi-time/SRE que justifique o custo de infraestrutura, consistência eventual, observabilidade distribuída e risco de criar um *monólito distribuído*.

### Alternativa B: Monólito Tradicional em Camadas Técnicas (`controller/`, `service/`, `repository/`)
- **Descrição:** organizar toda a aplicação apenas por camadas técnicas sem fronteiras de domínio verificadas.
- **Motivo da não adoção:** facilita o acoplamento cruzado entre domínios e dificulta a manutenção e eventual extração futura de módulos; diverge da recomendação oficial de *package-by-feature* do Spring Boot.

---

## Vantagens e Desvantagens

### Vantagens
- Menor custo inicial de infraestrutura, deploy e operação (um artefato implantável e um banco PostgreSQL).
- Transações ACID simples e confiáveis para o núcleo de pedidos.
- Fronteiras modulares verificadas automaticamente no CI via Spring Modulith, evitando degradação arquitetural.
- Baixa latência na comunicação interna e depuração/testes integrados mais diretos.

### Desvantagens
- Escalabilidade inicial acoplada à unidade de deploy (escala-se a aplicação como um todo).
- Exige disciplina arquitetural na governança do banco de dados para evitar *joins* ou acessos diretos entre tabelas de módulos distintos.
- Falhas severas de recursos (ex.: exaustão de memória/threads em um módulo) podem afetar os demais se não houver isolamento de pools e limites adequados.

---

## Consequências

- A estrutura de pacotes seguirá `package-by-feature` com subpacotes `internal/` inacessíveis a outros módulos.
- O pipeline de CI deverá executar obrigatoriamente o teste `ApplicationModules.of(PedidosApplication.class).verify()`.
- A decisão deverá ser reavaliada caso surjam drivers concretos como: crescimento para múltiplos times com ciclos independentes de deploy, requisitos de escala fortemente assimétricos entre módulos ou isolamento regulatório específico (ex.: escopo PCI-DSS em pagamentos).
