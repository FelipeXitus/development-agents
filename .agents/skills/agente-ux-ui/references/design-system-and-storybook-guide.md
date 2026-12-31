# Guia de Design System (`packages/ui/`), Tailwind, Radix/`shadcn/ui` e Storybook

## 1. Estrutura Alvo de `packages/ui/`

```text
packages/ui/
├── package.json
├── tsconfig.json
├── .storybook/
│   ├── main.ts
│   └── preview.ts
└── src/
    ├── index.ts                 # Exportações públicas controladas do Design System
    ├── styles/
    │   └── tokens.css           # Variáveis CSS semânticas (light/dark, tipografia, radius, spacing)
    ├── lib/
    │   └── cn.ts                # Utilitário clsx + tailwind-merge
    └── components/
        └── <componente>/
            ├── <componente>.tsx
            └── <componente>.stories.tsx
```

## 2. Princípios de Design System

1. **Tokens semânticos antes de cores literais:** usar `--background`, `--foreground`, `--primary`, `--destructive`, `--muted`, `--ring` em vez de hexadecimais espalhados em componentes.
2. **Primitivos acessíveis (Radix UI + `shadcn/ui`):** delegar foco, *focus trap*, `Escape`, navegação por setas e atributos ARIA ao Radix UI sempre que existir primitivo correspondente (`Dialog`, `DropdownMenu`, `Select`, `Tabs`, `Popover`, `Tooltip`).
3. **API previsível e composável:** expor `className`, `ref` (`forwardRef` ou `ref` prop no React 19) e variantes claras (`variant`, `size`) sem acoplar lógica de API ou roteamento.
4. **Cobertura de estados no Storybook:** cada componente deve documentar ao menos os estados `Default`, `Hover/Focus`, `Disabled`, `Error/Invalid` e `Loading` (quando aplicável), além de tema claro/escuro.
