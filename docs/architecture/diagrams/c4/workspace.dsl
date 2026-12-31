workspace "Sistema de Gerenciamento de Pedidos" "Arquitetura inicial C4 (Contexto, Containers e Componentes) do Sistema de Gerenciamento de Pedidos em Java, Spring Boot e PostgreSQL." {

    model {
        cliente = person "Cliente" "Usuario final ou canal consumidor (Web/Mobile) que cria e acompanha pedidos."
        operador = person "Operador de Pedidos" "Usuario interno que consulta, gerencia status e trata excecoes de pedidos."

        provedorIdentidade = softwareSystem "Provedor de Identidade (IdP)" "Autentica usuarios e emite tokens de acesso (ex.: OAuth2/OIDC - a confirmar)." "External"
        gatewayPagamento = softwareSystem "Gateway de Pagamento" "Processa autorizacoes, capturas e estornos de pagamentos (integracao externa prevista)." "External"
        servicoNotificacao = softwareSystem "Servico de Notificacao" "Envia notificacoes por e-mail, SMS ou push sobre o status do pedido (integracao externa prevista)." "External"

        sistemaPedidos = softwareSystem "Sistema de Gerenciamento de Pedidos" "Gerencia o ciclo de vida de pedidos, garantindo integridade transacional, idempotencia e observabilidade." {

            apiPedidos = container "API de Pedidos (Monolito Modular)" "Expoe a API REST, aplica regras de negocio em modulos isolados e publica eventos transacionais." "Java / Spring Boot / Spring Modulith" {
                moduloPedidos = component "Modulo de Pedidos (orders)" "Gerencia criacao, consulta, maquina de estados, historico e idempotencia de pedidos." "Spring MVC / Spring Modulith"
                moduloClientes = component "Modulo de Clientes (customers)" "Fornece dados e validacoes de clientes associados aos pedidos." "Spring Modulith"
                moduloCatalogo = component "Modulo de Catalogo (catalog)" "Fornece informacoes e precos de produtos para composicao dos itens do pedido." "Spring Modulith"
                moduloEstoque = component "Modulo de Estoque (inventory)" "Controla disponibilidade e reserva de itens (premissa de modulo interno a confirmar)." "Spring Modulith"
                moduloPagamentos = component "Modulo de Pagamentos (payments)" "Consome eventos de pedido e integra-se ao Gateway de Pagamento via RestClient." "Spring Modulith / RestClient"
                moduloNotificacoes = component "Modulo de Notificacoes (notifications)" "Consome eventos de mudanca de status e dispara notificacoes externas." "Spring Modulith / RestClient"
                eventRegistry = component "Event Publication Registry" "Persiste eventos de dominio na mesma transacao do pedido para entrega confiavel entre modulos." "Spring Modulith Events JDBC"
                moduloShared = component "Nucleo Compartilhado (shared)" "Tratamento global de erros (RFC 9457), seguranca (SecurityFilterChain) e observabilidade (Actuator/Micrometer)." "Spring Boot / Spring Security"
            }

            bancoDados = container "Banco de Dados Relacional" "Armazena dados transacionais de pedidos, itens, historico, chaves de idempotencia e registro de eventos (event_publication)." "PostgreSQL" "Database"
        }

        # Relacionamentos de Contexto e Containers
        cliente -> sistemaPedidos "Cria e acompanha pedidos" "HTTPS / REST JSON"
        operador -> sistemaPedidos "Consulta e gerencia pedidos" "HTTPS / REST JSON"
        cliente -> provedorIdentidade "Autentica-se e obtem token" "HTTPS / OAuth2-OIDC"
        operador -> provedorIdentidade "Autentica-se e obtem token" "HTTPS / OAuth2-OIDC"

        sistemaPedidos -> provedorIdentidade "Valida tokens JWT / chaves publicas" "HTTPS / JWKS"
        sistemaPedidos -> gatewayPagamento "Solicita autorizacao/captura de pagamento" "HTTPS / REST JSON"
        sistemaPedidos -> servicoNotificacao "Envia notificacoes de status" "HTTPS / REST JSON"

        cliente -> apiPedidos "Consome endpoints /api/v1/orders" "HTTPS / REST JSON"
        operador -> apiPedidos "Consome endpoints administrativos de pedidos" "HTTPS / REST JSON"
        apiPedidos -> bancoDados "Le e persiste dados transacionais e eventos" "JDBC / TLS (HikariCP)"
        apiPedidos -> provedorIdentidade "Valida assinaturas e claims de tokens" "HTTPS / JWKS"
        apiPedidos -> gatewayPagamento "Envia requisicoes de pagamento via RestClient" "HTTPS / REST JSON"
        apiPedidos -> servicoNotificacao "Envia solicitacoes de notificacao via RestClient" "HTTPS / REST JSON"

        # Relacionamentos de Componentes
        cliente -> moduloPedidos "Envia requisicoes REST de pedidos" "HTTPS / JSON"
        operador -> moduloPedidos "Gerencia e consulta pedidos" "HTTPS / JSON"

        moduloPedidos -> moduloShared "Utiliza seguranca, RFC 9457 e metricas" "In-process"
        moduloPedidos -> moduloClientes "Valida existencia do cliente" "Interface de Modulo"
        moduloPedidos -> moduloCatalogo "Consulta precos e dados dos produtos" "Interface de Modulo"
        moduloPedidos -> moduloEstoque "Verifica e reserva itens do pedido" "Interface de Modulo / Eventos"
        moduloPedidos -> bancoDados "Persiste pedidos, itens, historico e idempotency_keys" "JPA / JDBC"
        moduloPedidos -> eventRegistry "Publica eventos de dominio na mesma transacao" "Spring Modulith Events"

        moduloClientes -> bancoDados "Le e persiste dados de clientes" "JPA / JDBC"
        moduloCatalogo -> bancoDados "Le dados de catalogo de produtos" "JPA / JDBC"
        moduloEstoque -> bancoDados "Atualiza saldos e reservas com controle de concorrencia" "JPA / JDBC"

        eventRegistry -> bancoDados "Persiste e atualiza tabela event_publication" "JDBC"
        eventRegistry -> moduloPagamentos "Entrega OrderCreatedEvent de forma confiavel" "Evento Assincrono"
        eventRegistry -> moduloNotificacoes "Entrega eventos de mudanca de status" "Evento Assincrono"

        moduloPagamentos -> gatewayPagamento "Executa cobranca/estorno com timeouts e SslBundles" "RestClient / HTTPS"
        moduloPagamentos -> moduloPedidos "Notifica resultado do pagamento" "Evento de Dominio"
        moduloNotificacoes -> servicoNotificacao "Dispara e-mail/SMS/push" "RestClient / HTTPS"
        moduloShared -> provedorIdentidade "Valida tokens de acesso" "Spring Security / JWKS"
    }

    views {
        systemContext sistemaPedidos "SystemContext" "Diagrama de Contexto (C4 Nivel 1) - Sistema de Gerenciamento de Pedidos" {
            include *
            autoLayout lr
        }

        container sistemaPedidos "Containers" "Diagrama de Containers (C4 Nivel 2) - Sistema de Gerenciamento de Pedidos" {
            include *
            autoLayout lr
        }

        component apiPedidos "Components" "Diagrama de Componentes (C4 Nivel 3) - Monolito Modular da API de Pedidos" {
            include *
            autoLayout tb
        }

        styles {
            element "Person" {
                shape Person
                background "#08427B"
                color "#ffffff"
            }
            element "Software System" {
                background "#1168BD"
                color "#ffffff"
            }
            element "External" {
                background "#999999"
                color "#ffffff"
            }
            element "Container" {
                background "#438DD5"
                color "#ffffff"
            }
            element "Component" {
                background "#85BBF0"
                color "#000000"
            }
            element "Database" {
                shape Cylinder
                background "#438DD5"
                color "#ffffff"
            }
        }
    }

    configuration {
        scope softwaresystem
    }
}
