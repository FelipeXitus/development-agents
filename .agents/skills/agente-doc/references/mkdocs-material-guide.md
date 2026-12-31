# Guia de MkDocs Material e Mermaid (`agente-doc`)

## 1. Instalação Local Recomendada (Isolada em `.venv`)

```powershell
python -m venv .venv
.\.venv\Scripts\pip install -r requirements-docs.txt
.\.venv\Scripts\mkdocs build --strict
# Preview local:
.\.venv\Scripts\mkdocs serve
```

> Nunca versionar `.venv/` nem `site/` (ambos já estão listados no `.gitignore`).

## 2. Configuração Essencial de `mkdocs.yml`

- **`docs_dir: docs`**: toda página publicada em `nav:` deve residir dentro de `docs/` (arquivos fora de `docs/` não entram no site gerado).
- **Tema Material (`name: material`)**:
  - Idioma `language: pt` para busca e interface em português.
  - Alternância de paleta claro/escuro e navegação por abas/seções (`navigation.tabs`, `navigation.sections`, `content.code.copy`).
- **Suporte Nativo a Mermaid:** configurar `pymdownx.superfences` com `custom_fences` apontando `name: mermaid`, `class: mermaid` e `format: !!python/name:pymdownx.superfences.fence_code_format`.
- **Links internos relativos:** usar sempre caminhos relativos válidos dentro de `docs/` para que `mkdocs build --strict` passe sem warnings ou erros.

## 3. Critério de Qualidade para Publicação

- `verify-docs.ps1 -Action nav` aprovado (100% dos caminhos em `mkdocs.yml` existentes).
- `verify-docs.ps1 -Action mermaid` aprovado (todos os blocos Mermaid balanceados e com tipo suportado).
- `mkdocs build --strict` aprovado sem warnings quando o ambiente Python + `mkdocs-material` estiver instalado (caso contrário, registrar explicitamente como `Pendente`).
