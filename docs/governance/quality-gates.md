# Catálogo de Quality Gates Automatizados (QG-01 a QG-08)

Este documento define os **Quality Gates determinísticos** da plataforma `development-agents`, executáveis localmente via [scripts/run-quality-gates.ps1](../../scripts/run-quality-gates.ps1) e automaticamente no GitHub Actions via [.github/workflows/quality-gates.yml](../../.github/workflows/quality-gates.yml).

---

## 1. Matriz de Quality Gates

| Gate | Domínio | Scripts / Ferramentas Executadas | Política | Condição de Falha |
| --- | --- | --- | --- | --- |
| **QG-01** | Governança, Skills, Links e Comunicação | `check-orchestration.ps1` + `validate-messages.ps1` | **Bloqueante** | Artefato obrigatório ausente, link interno quebrado ou violação do protocolo de mensagens |
| **QG-02** | Memória 3 Níveis, RAG e Orçamento de Tokens | `memory-manager.ps1 -Action audit` + `token-budget-report.ps1 -Strict` | **Bloqueante** | Memória Nível 1/2 ausente ou qualquer camada excedendo o teto de tokens |
| **QG-03** | Segurança Base, Segredos e Dependências | `devsecops-check.ps1 -Action secrets` + `devsecops-check.ps1 -Action deps` (+ `check-tech-health.ps1` quando ativo) | **Bloqueante** | `.env` rastreado, segredo hardcoded ou vulnerabilidade `high`/`critical` em `npm audit` |
| **QG-04** | Produto, Arquitetura C4 e Banco de Dados | `validate-requirements.ps1` + `verify-database.ps1` (+ `structurizr.ps1 -Action validate` quando `-IncludeStructurizr`) | **Bloqueante** | ID duplicado em histórias, `DATABASE_URL` hardcoded, SQL bloqueado ou DSL C4 inválido |
| **QG-05** | Código Backend, Frontend, Design System e Review | `verify-backend.ps1` + `verify-frontend.ps1` + `verify-ui-system.ps1` + `run-review-checks.ps1` | **Bloqueante** (quando houver código) | Falha de lint/typecheck/build, segredo em `VITE_*` ou acoplamento HTTP em `packages/ui/` |
| **QG-06** | Qualidade e Testes Automatizados (QA) | `run-qa-checks.ps1 -Action all` | **Bloqueante** (quando houver suítes) | Qualquer teste unitário, de componente, contrato ou E2E falho |
| **QG-07** | Documentação e Portal MkDocs Material | `verify-docs.ps1 -Action all` | **Bloqueante** (`nav`/`mermaid`; `build` em CI) | Página ausente em `mkdocs.yml` ou erro estrutural em bloco Mermaid |
| **QG-08** | Governança de Release e Performance | `verify-governance.ps1` + `run-perf-checks.ps1` (Blocos 4 e 5) | **Advisory** (PR) / **Bloqueante** (Release) | Violação de Conventional Commits/SemVer/Release checklist ou regressão de budget de performance |

---

## 2. Regra de Classificação Honesta

Todo gate registra no relatório `docs/governance/quality-gates-report.json` exatamente um status verificável:
- `passed`: executado de verdade e aprovado (`exit code 0`).
- `failed`: executado de verdade e reprovado (`exit code != 0`).
- `pending`: pré-requisito externo/local ausente (ex.: `mkdocs` local não instalado ou Structurizr não invocado neste runner).
- `not_applicable`: escopo ainda inexistente no repositório (ex.: `apps/` pré-código ou agente ainda em bloco futuro).

---

## 3. Execução Local

```powershell
# Rodar todos os Quality Gates e gerar relatório JSON
powershell -ExecutionPolicy Bypass -File "scripts/run-quality-gates.ps1" -WriteReport

# Rodar apenas gates específicos
powershell -ExecutionPolicy Bypass -File "scripts/run-quality-gates.ps1" -Gates "QG-01,QG-02,QG-03"
```
