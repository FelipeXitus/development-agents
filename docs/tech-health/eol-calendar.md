# Calendário de Fim de Suporte (EOL) — Plataforma `development-agents`

- **Última Atualização:** 2026-12-31
- **Responsável:** `agente-tech-health`
- **Política:** datas exatas de EOL não verificadas em fonte oficial nesta execução são mantidas como `Em Aberto` até consulta confirmada ao fabricante / `endoflife.date`.

---

| Tecnologia / Imagem | Versão em Uso | Origem no Repositório | Status de Suporte | Data EOL (Fonte Oficial) | Risco | Ação Recomendada |
| --- | --- | --- | --- | --- | --- | --- |
| **Node.js** | `v24.12.0` | Ambiente local | Ativo (LTS) | `Em Aberto` (validar ciclo oficial Node.js 24 LTS) | Baixo | Manter na linha 24 LTS |
| **PostgreSQL + `pgvector`** | `pgvector/pgvector:pg16` | `infra/docker/docker-compose.local.yml` | Ativo | `Em Aberto` (validar ciclo oficial PostgreSQL 16) | Baixo | Acompanhar minor patches de segurança |
| **pgAdmin 4** | `dpage/pgadmin4:8.14` | `infra/docker/docker-compose.local.yml` (`--profile tools`) | Atenção (tag fixa) | `Em Aberto` | Médio | Revisar versão mais recente antes de uso regular (apenas dev local) |
| **Python (Docs)** | `3.14.2` | Ambiente local | Ativo | `Em Aberto` | Baixo | Compatível com `requirements-docs.txt` |
| **MkDocs Material** | `>=9.6,<10.0` | `requirements-docs.txt` | Ativo | `Em Aberto` | Baixo | Fixar lock/versão exata ao criar `.venv` |
| **Structurizr WAR** | `2026.10.26` (Java `26.0.2`) | `C:\Tools\Structurizr\structurizr.war` | Ativo | `Em Aberto` | Baixo | Monitorar compatibilidade com Java 26+ (`--enable-final-field-mutation`) |
| **GitHub Actions** | `checkout@v4`, `setup-python@v5`, `upload-artifact@v4` | `.github/workflows/` | Ativo | `Em Aberto` | Baixo | Configurar Dependabot (`package-ecosystem: github-actions`) via `agente-devsecops` |
