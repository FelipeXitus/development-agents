# Relatório DevSecOps — <Escopo>

- **Data:** AAAA-MM-DD
- **Responsável:** `agente-devsecops`
- **Escopo Auditado:** <Branch / PR / Diretórios>
- **Status Geral:** Aprovado | Aprovado com Ressalvas | Reprovado | Parcial (Pendente)

---

## 1. Resumo das Validações Executadas

| Controle | Ferramenta / Comando | Resultado (`Validado` / `Falhou` / `Pendente` / `Não aplicável`) | Observações |
| --- | --- | --- | --- |
| Ambiente e CLIs | `devsecops-check.ps1 -Action env` | ... | ... |
| Detecção de credenciais | `devsecops-check.ps1 -Action secrets` | ... | ... |
| Dependências (SCA) | `npm audit` | ... | ... |
| Análise estática (SAST) | ESLint | ... | ... |
| Contêineres / Compose | Docker / Compose | ... | ... |
| Infraestrutura (IaC) | Terraform (`fmt` / `validate`) | ... | ... |

## 2. Achados e Vulnerabilidades

| ID | Severidade (`Crítica`/`Alta`/`Média`/`Baixa`) | Categoria | Local | Descrição | Ação Recomendada |
| --- | --- | --- | --- | --- | --- |
| SEC-01 | — | — | — | — | — |

## 3. Limitações de Ferramentas e Pendências

- Listar claramente qualquer ferramenta indisponível no ambiente local ou etapa adiada para próxima onda.
