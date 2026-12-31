# Guia de Contêineres — Docker e Docker Compose

## 1. Padrão de Hardening para `Dockerfile`

1. **Multi-stage build:** separar etapa de build/compilação (`builder`) da imagem final enxuta (`runner`).
2. **Imagens base fixadas:** evitar `:latest`; fixar versão específica (ex.: `node:24-alpine` ou digest SHA256 em produção).
3. **Usuário não-root:** executar o processo com usuário sem privilégios (`USER node` ou usuário dedicado criado com `adduser`).
4. **`.dockerignore` obrigatório:** excluir `.git`, `node_modules`, `.env*`, `coverage`, `docs`, `infra/terraform/.terraform`.
5. **Zero segredos na imagem:** nunca passar credenciais via `ENV` ou `ARG` persistidos em layers; injetar apenas em runtime.
6. **Healthcheck explícito:** configurar `HEALTHCHECK` ou probes compatíveis com o orquestrador alvo.

## 2. Padrão para Docker Compose Local (`infra/docker/`)

- Manter o compose de desenvolvimento em `infra/docker/docker-compose.local.yml`.
- Carregar credenciais exclusivamente via variáveis de ambiente (`.env` local não versionado, documentado em `.env.example`), usando sintaxe de obrigatoriedade (`${VAR:?mensagem}`) para senhas.
- Definir `healthcheck` em todos os serviços de infraestrutura (ex.: `pg_isready` para PostgreSQL).
- Utilizar volumes nomeados para persistência local e redes isoladas dedicadas.
- Expor apenas portas necessárias em `127.0.0.1` quando aplicável (`127.0.0.1:5432:5432`) para reduzir exposição na rede local.

## 3. Verificação de Imagens e Compose

- Validar configuração do Compose com `docker compose -f infra/docker/docker-compose.local.yml config` (com `.env` ou variáveis definidas).
- Validar build de `Dockerfile` localmente com `docker build` e, quando disponível, varredura de vulnerabilidades (ex.: `docker scout` ou Trivy em CI).
- Se o Docker Daemon estiver desligado ou inacessível, registrar explicitamente como `Pendente` (nunca afirmar que a imagem foi verificada).
