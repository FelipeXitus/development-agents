# Guia de Fluxos UX, Responsividade e Acessibilidade (WCAG 2.1 AA)

## 1. Checklist Essencial WCAG 2.1 AA

1. **Perceptível:**
   - Contraste mínimo **4.5:1** para texto normal e **3:1** para texto grande (≥ 18pt / 14pt bold) e bordas/ícones funcionais.
   - Nunca depender exclusivamente de cor para comunicar erro, sucesso ou status.
   - Alternativas textuais (`alt` em imagens informativas; `aria-hidden="true"` em ícones puramente decorativos).
2. **Operável:**
   - 100% das ações executáveis via teclado (`Tab`, `Shift+Tab`, `Enter`, `Space`, `Escape`, setas) em ordem lógica.
   - Indicador de foco claramente visível (`focus-visible:ring-2`).
   - Alvos interativos confortáveis (recomendado ≥ 44×44px em touch) e respeito a `prefers-reduced-motion`.
3. **Compreensível:**
   - Todo campo de formulário possui `<label>` visível e associado (`htmlFor`/`id`), mensagens de erro claras vinculadas por `aria-describedby` e `aria-invalid="true"`.
   - Microcopy consistente em português (rótulos de ação claros: "Criar pedido" em vez de "OK").
4. **Robusto:**
   - HTML semântico (`<header>`, `<nav>`, `<main>`, `<section>`, `<button>`, `<a>`) e uso correto de ARIA (não usar `div` clicável no lugar de `button`).

## 2. Responsividade e Estados de Tela

Toda especificação em `docs/design/` deve cobrir explicitamente:
- **Breakpoints:** Mobile (`< 640px`), Tablet (`640px–1024px`) e Desktop (`≥ 1024px`).
- **Estados obrigatórios:** `Initial/Default`, `Loading` (skeleton/spinner acessível), `Empty` (mensagem + CTA claro), `Error` (feedback recuperável + ação de retry) e `Forbidden/Unauthorized`.

## 3. Fluxos de Navegação em Mermaid

Usar `flowchart LR` ou `flowchart TD` com rótulos entre aspas para mapear entradas, decisões do usuário, desvios de erro e saídas de cada jornada antes da implementação no `agente-dev-front`.
