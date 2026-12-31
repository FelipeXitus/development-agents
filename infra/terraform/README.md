# Infraestrutura como Código (Terraform)

Este diretório é gerenciado pelo **`agente-devsecops`** e reserva a estrutura modular para evolução da plataforma para Cloud.

## Status Atual

- **Provedor Cloud:** `Em Aberto` (aguardando definição arquitetural / ADR antes de criar recursos específicos de AWS, Azure ou GCP).
- **CLI local `terraform`:** não instalada no ambiente atual (validação `terraform fmt`/`validate` classificada como `Não aplicável` até a criação de arquivos `.tf` e instalação da CLI).

## Estrutura Alvo

```text
infra/terraform/
├── modules/          # Módulos reutilizáveis (rede, banco, compute, segredos, observabilidade)
└── environments/
    ├── dev/
    ├── staging/
    └── prod/
```
