# Estratégia de Backup e Recuperação — <Sistema>

- **Data:** AAAA-MM-DD
- **Responsável:** `agente-database` (em coordenação com `agente-devsecops`)
- **Status:** Draft | Aprovado

---

## 1. Objetivos de Recuperação

- **RPO (Recovery Point Objective):** `Em Aberto` (ex.: ≤ 5 min)
- **RTO (Recovery Time Objective):** `Em Aberto` (ex.: ≤ 30 min)
- **Retenção de backups:** diários / semanais / mensais (a confirmar)

## 2. Mecanismos de Backup

- **Ambiente local / snapshots pontuais:** `pg_dump -Fc` (sem credenciais hardcoded).
- **Produção (Cloud):** backup automatizado + arquivamento contínuo de WAL para **PITR** (provisionado via `agente-devsecops` após escolha do provedor Cloud).

## 3. Procedimento de Restore e Rotina de Testes

1. Restaurar em instância isolada de homologação (`pg_restore` ou PITR).
2. Validar integridade referencial, contagem de registros críticos e execução de smoke queries.
3. Registrar data, tempo real de restore e resultado do teste.
