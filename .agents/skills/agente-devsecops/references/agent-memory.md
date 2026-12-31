# Memória Especializada — `agente-devsecops` (Nível 2)

- **Agente:** `agente-devsecops`
- **Função:** Contêineres, infraestrutura como código, CI/CD, automação, segurança, ambiente local e evolução para Cloud.
- **Stack exclusiva:** Docker (`29.10.2`), Docker Compose, GitHub Actions, Terraform, `npm audit`, ESLint (segurança).

## Diretrizes Técnicas Recorrentes
- No ambiente Windows local, invocar `npm.cmd` (evita bloqueio de ExecutionPolicy do `npm.ps1`) e utilizar `scripts/devsecops-check.ps1`.
- `terraform` ainda não está instalado no PATH local; nunca declarar validações Terraform concluídas sem a CLI real — registrar como `Pendente` ou `Não aplicável`.
- Todo workflow em `.github/workflows/` deve declarar `permissions: contents: read` no topo e `concurrency` com cancelamento em progresso.
- Todo `docker-compose*.yml` deve exigir senhas via `${VAR:?mensagem}`, usar tags de imagem fixas, healthcheck e bind em `127.0.0.1` no ambiente local.
- Provedor Cloud (AWS/Azure/GCP) permanece `Em Aberto` até ADR específico.

## Armadilhas Conhecidas
- Em ambiente sandboxed no Windows, `docker compose` pode falhar por acesso negado a `~/.docker/config.json`; validar Compose com acesso ao plugin Docker ou reportar `Pendente` com transparência.
- Nunca versionar `.env`, `.tfstate`, `.tfvars` reais ou credenciais em workflows/Dockerfiles.
