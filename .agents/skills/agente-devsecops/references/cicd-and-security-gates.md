# Guia de CI/CD e Gates de Segurança (GitHub Actions)

## 1. Princípios de Hardening em GitHub Actions

1. **Menor privilégio:** declarar `permissions: contents: read` no topo de todo workflow, concedendo permissões adicionais apenas no job que realmente precisar.
2. **Concorrência controlada:** usar `concurrency` por branch/PR com `cancel-in-progress: true` para economizar minutos de runner.
3. **Zero segredos em logs:** usar `${{ secrets.* }}` e nunca imprimir variáveis sensíveis em `echo` ou debug.
4. **Falha explícita (fail-closed):** gates de segurança obrigatórios não devem usar `continue-on-error: true` em produção.

## 2. Camadas de Controle no Pipeline

| Camada | Ferramenta | Política Recomendada |
| --- | --- | --- |
| **Governança & Links** | Script `check-orchestration.ps1` / validação CI | Bloqueia PR se artefatos de governança ou links ativos quebrarem |
| **Detecção de Credenciais** | Varredura de segredos (`devsecops-check.ps1` / Gitleaks em CI) | **Bloqueante** para qualquer arquivo `.env` rastreado ou chave/token exposto |
| **SAST (Código)** | ESLint (com plugins de segurança) + CodeQL/SonarQube (Onda 3) | **Bloqueante** para erros de lint e achados de segurança de alta severidade |
| **SCA (Dependências)** | `npm audit --audit-level=high` | **Bloqueante** para vulnerabilidades `high`/`critical` sem exceção documentada |
| **Contêineres** | `docker build` + validação Compose + scan de imagem | **Bloqueante** se build falhar ou houver vulnerabilidade crítica na imagem |
| **IaC (Terraform)** | `terraform fmt -check` + `terraform validate` | **Bloqueante** para sintaxe/formatação inválida quando houver arquivos `.tf` |

## 3. Evolução Progressiva do CI por Onda

- **Onda 1 (Atual):** workflow `.github/workflows/ci-governance.yml` validando governança, links, proteção de `.env`/segredos e sintaxe básica de arquivos de infra.
- **Onda 2 (Monorepo Turborepo):** ativar jobs de `npm ci`, `turbo run lint typecheck test build` e `npm audit --audit-level=high`.
- **Onda 3 (Hardening & QA):** integrar testes E2E (Playwright/Newman), SonarQube Community Build, varredura de imagens Docker e checks Terraform.
