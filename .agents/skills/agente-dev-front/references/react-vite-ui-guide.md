# Guia Técnico — React, Vite, Tailwind CSS, shadcn/ui, Zod e React Hook Form

## 1. Estrutura Modular Recomendada (`apps/web/`)

```text
apps/web/
├── index.html
├── vite.config.ts
├── src/
│   ├── main.tsx
│   ├── App.tsx
│   ├── lib/                     # Utilitários (cliente HTTP/GraphQL, env tipado com Zod)
│   └── features/
│       └── <dominio>/
│           ├── pages/           # Telas/rotas do domínio (consomem packages/ui/)
│           ├── components/      # Composição específica da feature (sem recriar primitivos base)
│           ├── schemas/         # Schemas Zod compartilhados com formulários/respostas
│           ├── services/        # Chamadas tipadas à API
│           └── hooks/           # Hooks customizados da feature
└── package.json
```

## 2. Formulários com Zod + React Hook Form

- Definir o schema Zod como fonte única de validação e inferir o tipo TypeScript via `z.infer<typeof schema>`.
- Integrar com `useForm<FormValues>({ resolver: zodResolver(schema) })`.
- Desabilitar botão de envio durante `isSubmitting` para prevenir submissões duplicadas.
- Mapear erros retornados pela API (ex.: RFC 9457 / `400` / `409`) de forma clara na interface sem expor stack traces.

## 3. Estilização e Acessibilidade (Tailwind CSS + `shadcn/ui`)

- Priorizar composição consumindo exclusivamente os componentes e tokens exportados por `packages/ui/` (propriedade de `agente-ux-ui`), sem duplicar primitivos `shadcn/ui` dentro de `apps/web/`.
- Usar HTML semântico (`<main>`, `<nav>`, `<button>`, `<label htmlFor=...>`) e suporte completo a teclado/foco visível.
- Garantir layout responsivo (mobile e desktop) e contraste adequado de texto/controles.
- Fornecer rótulos acessíveis (`aria-label` / roles semânticos) que facilitem tanto usuários quanto testes do `agente-qa` (React Testing Library e Playwright).

## 4. Variáveis de Ambiente e Segurança no Cliente

- Validar variáveis `import.meta.env` na inicialização usando Zod (ex.: `VITE_API_BASE_URL`).
- Nunca armazenar segredos ou chaves privadas em `VITE_*`.
- Evitar injeção direta de HTML (`dangerouslySetInnerHTML`) e validar URLs externas antes de renderizá-las em links.
