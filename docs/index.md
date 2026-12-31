# Development Agents — Portal de Documentação

Bem-vindo à documentação técnica e funcional consolidada da plataforma multiagente **Development Agents** (`Antigravity + Gemini + Serena + Context7 + Turborepo + GitHub Actions + MkDocs Material`).

---

## Mapa do Portal

- **Plataforma Multiagente:** conheça os 8 agentes ativos em [Catálogo de Agentes](agents/catalogo-agentes.md), o [Protocolo de Handoff](agents/protocolo-handoff.md) e a [Estratégia de Contexto, Memória e RAG](agents/estrategia-contexto-memoria-rag.md).
- **Memória Persistente:** consulte as diretrizes globais em [Memória Global (Nível 1)](memory/global-memory.md) e o histórico em [Log de Decisões e Marcos](memory/decisions-log.md).
- **Arquitetura:** especificações técnicas, ADRs e diagramas (fonte única C4 em `docs/architecture/diagrams/c4/workspace.dsl`).
- **Documentação Funcional:** guias de negócio e jornadas em [Visão Geral Funcional](functional/README.md).

---

## Fluxo Resumido de Publicação

```mermaid
flowchart LR
    SPEC["Arquitetura & ADRs"] --> DOC["agente-doc"]
    CODE["Implementação & Contratos"] --> DOC
    QA["Evidências de QA & Review"] --> DOC
    DOC --> MK["MkDocs Material + Mermaid"]
```
