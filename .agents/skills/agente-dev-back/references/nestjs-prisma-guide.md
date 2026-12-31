# Guia Técnico — NestJS, Prisma, REST/OpenAPI e GraphQL

## 1. Estrutura Modular Recomendada (`apps/api/`)

```text
apps/api/
├── prisma/
│   ├── schema.prisma
│   └── migrations/
├── src/
│   ├── main.ts                  # Bootstrap, ValidationPipe, Swagger/OpenAPI, shutdown hooks
│   ├── app.module.ts
│   ├── common/                  # Filters, interceptors, decorators, guards, pipes
│   ├── prisma/                  # PrismaModule + PrismaService (lifecycle hooks)
│   └── modules/
│       └── <dominio>/
│           ├── <dominio>.module.ts
│           ├── <dominio>.controller.ts   # REST + decorators @ApiTags / @ApiResponse
│           ├── <dominio>.resolver.ts     # GraphQL (quando previsto na arquitetura)
│           ├── <dominio>.service.ts
│           ├── dto/                      # class-validator + class-transformer
│           └── __tests__/                # Testes unitários iniciais (*.spec.ts)
└── package.json
```

## 2. Validação e Transformação (`class-validator` + `class-transformer`)

- Configurar `ValidationPipe` globalmente em `main.ts`:
  - `whitelist: true` (remove propriedades não declaradas nos DTOs)
  - `forbidNonWhitelisted: true` (rejeita payloads com campos inesperados)
  - `transform: true` (converte payloads/params para instâncias tipadas)
- Separar DTOs de entrada (`Create*Dto`, `Update*Dto`, `Query*Dto`) de DTOs de resposta (`*ResponseDto`).

## 3. Persistência com Prisma e PostgreSQL

- Centralizar a conexão em `PrismaService` implementando `OnModuleInit` e `OnModuleDestroy` (com `app.enableShutdownHooks()`).
- Usar `select` ou mapeadores explícitos para evitar over-fetching e exposição acidental de campos sensíveis.
- Tratar erros conhecidos do Prisma (`P2002` conflito de unicidade, `P2025` registro não encontrado) convertendo-os em exceções HTTP/GraphQL sem vazar detalhes internos de SQL/stack trace.
- Executar `npx.cmd prisma validate` sempre que `schema.prisma` for alterado.

## 4. Contratos REST (OpenAPI/Swagger) e GraphQL

- **REST + OpenAPI/Swagger:** versionar rotas (`/api/v1/...`), documentar DTOs com `@ApiProperty`, status de sucesso e erro (`@ApiBadRequestResponse`, `@ApiUnauthorizedResponse`, `@ApiForbiddenResponse`, `@ApiNotFoundResponse`), e padronizar paginação/filtros.
- **GraphQL (quando aplicável):** manter tipagem estrita de inputs/outputs, proteger resolvers com os mesmos Guards JWT/RBAC e evitar problemas N+1 (DataLoader / `include` controlado).

## 5. Testes Unitários Iniciais

- Cobrir regras de negócio de `*.service.ts`, lógica de autorização (`Guards`) e cenários de erro esperados.
- Mockar `PrismaService` e clientes externos para que testes unitários sejam rápidos, isolados e determinísticos (sem depender de banco ativo).
