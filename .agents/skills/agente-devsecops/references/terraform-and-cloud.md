# Guia de Infraestrutura como Código — Terraform e Evolução para Cloud

## 1. Organização de Diretórios (`infra/terraform/`)

```text
infra/terraform/
├── README.md
├── modules/              # Módulos reutilizáveis (rede, banco, compute, observabilidade)
└── environments/
    ├── dev/
    ├── staging/
    └── prod/
```

## 2. Regras Obrigatórias de IaC

1. **Não inventar provedor cloud:** aguardar definição arquitetural (ADR) sobre o provedor alvo (AWS, Azure, GCP ou on-premises) antes de provisionar recursos específicos.
2. **Estado remoto e locking:** nunca versionar `*.tfstate` ou `*.tfstate.backup` no Git; configurar backend remoto com criptografia e lock antes do primeiro `apply` em ambiente compartilhado.
3. **Sem segredos em código Terraform:** nunca incluir senhas ou tokens em `.tf` ou `.tfvars` versionados; usar cofre de segredos gerenciado (Secrets Manager / Key Vault) ou injeção via CI.
4. **Validação determinística:** executar sempre `terraform fmt -check -recursive` e `terraform validate` antes de qualquer `plan`.
5. **Revisão humana obrigatória:** `terraform apply` em `staging`/`prod` exige revisão prévia do `plan` e aprovação explícita.
