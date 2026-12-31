# Development Agents — Portal de Documentação

Bem-vindo à documentação técnica e funcional consolidada da plataforma multiagente **Development Agents** (`Antigravity + Gemini + Serena + Context7 + Turborepo + GitHub Actions + MkDocs Material`).

---

## Mapa do Portal

- **Plataforma Multiagente (12 Agentes Ativos):** conheça os 12 papéis em [Catálogo de Agentes](agents/catalogo-agentes.md), o [Protocolo de Handoff](agents/protocolo-handoff.md) e a [Estratégia de Contexto, Memória e RAG](agents/estrategia-contexto-memoria-rag.md).
- **Memória Persistente e RAG:** consulte [Memória Global (Nível 1)](memory/global-memory.md), [Log de Decisões](memory/decisions-log.md), [Base de Conhecimento (RAG)](knowledge/README.md) e [Relatório de Otimização de Tokens](knowledge/token-optimization-report.md).
- **Arquitetura, Dados e Design:** especificações/ADRs/C4 (`docs/architecture/`), [Persistência e Banco de Dados](database/README.md) e [UX/UI e Design System](design/README.md).
- **Documentação Funcional:** guias de negócio e jornadas pós-entrega em [Visão Geral Funcional](functional/README.md).

---

## Fluxo Resumido de Publicação

```mermaid
flowchart LR
    SPEC["Arquitetura & ADRs"] --> DOC["agente-doc"]
    CODE["Implementação & Contratos"] --> DOC
    QA["Evidências de QA & Review"] --> DOC
    DOC --> MK["MkDocs Material + Mermaid"]
```
