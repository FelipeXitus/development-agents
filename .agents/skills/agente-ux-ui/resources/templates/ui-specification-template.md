# Especificação de Interface (UX/UI) — <Tela ou Jornada>

- **Data:** AAAA-MM-DD
- **Responsável:** `agente-ux-ui`
- **Status:** Proposto | Validado | Entregue ao `agente-dev-front`
- **Histórias / Requisitos Relacionados:** `PRD-NNN`, `US-NNN`

---

## 1. Objetivo da Experiência e Persona

Descreva quem utiliza esta tela/fluxo e qual tarefa principal precisa concluir com o menor atrito possível.

## 2. Fluxo de Navegação (Mermaid)

```mermaid
flowchart LR
    A["Entrada da Jornada"] --> B["Tela Principal"]
    B --> C{"Ação Válida?"}
    C -->|Sim| D["Feedback de Sucesso"]
    C -->|Não| E["Mensagem de Erro Clara"]
```

## 3. Wireframe Estruturado e Hierarquia Visual

- **Cabeçalho / Navegação:** ...
- **Área Principal:** ...
- **Ações Primárias e Secundárias:** ...

## 4. Mapeamento para Componentes (`packages/ui/`)

| Elemento na Tela | Componente `packages/ui/` | Variantes / Props | Status (`Existente` / `Novo`) |
| --- | --- | --- | --- |
| ... | `Button` / `Input` / `Dialog` | ... | ... |

## 5. Mapa de Estados e Responsividade

| Estado / Breakpoint | Comportamento Visual e Feedback |
| --- | --- |
| **Loading** | Skeleton / indicador com `aria-busy="true"` |
| **Empty** | Mensagem orientativa + ação primária |
| **Error** | Alerta acessível (`role="alert"`) + opção de tentar novamente |
| **Mobile (< 640px)** | Empilhamento vertical, ações acessíveis ao polegar |
| **Desktop (>= 1024px)** | Layout em colunas / tabela responsiva |

## 6. Requisitos de Acessibilidade (WCAG 2.1 AA)

- Ordem de foco, atalhos de teclado, rótulos ARIA e contrastes críticos para esta tela.
