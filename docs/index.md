# Development Agents — Portal de Documentação

Bem-vindo à documentação técnica e funcional consolidada da plataforma multiagente **Development Agents** (`Antigravity + Gemini + Serena + Context7 + Turborepo + GitHub Actions + MkDocs Material`).

---

## Mapa do Portal

- **Manual Prático de Uso (Comece por Aqui):** guia passo a passo para criar novas aplicações de ponta a ponta com os 15 agentes em [Manual Prático de Uso](agents/manual-de-uso-multiagente.md).
- **Plataforma Multiagente (15 Agentes Ativos):** conheça os 15 papéis em [Catálogo de Agentes](agents/catalogo-agentes.md), o [Protocolo de Comunicação](agents/protocolo-comunicacao.md), o [Protocolo de Handoff](agents/protocolo-handoff.md) e a [Estratégia de Contexto, Memória e RAG](agents/estrategia-contexto-memoria-rag.md).
- **Memória Persistente, RAG e Aprendizagem Controlada:** consulte [Memória Global (Nível 1)](memory/global-memory.md), [Aprendizagem Controlada (4 Guardrails)](memory/learning/README.md), [Base de Conhecimento (RAG)](knowledge/README.md) e [Relatório de Otimização de Tokens](knowledge/token-optimization-report.md).
- **Arquitetura, Dados e Design:** especificações/ADRs/C4 (`docs/architecture/`), [Persistência e Banco de Dados](database/README.md) e [UX/UI e Design System](design/README.md).
- **Qualidade, Governança, Saúde Tecnológica e Performance:** [Governança e Releases](governance/README.md), [Quality Gates](governance/quality-gates.md), [Saúde Tecnológica](tech-health/README.md), [Performance](performance/README.md) e [Avaliação de Agentes](evals/README.md).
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
