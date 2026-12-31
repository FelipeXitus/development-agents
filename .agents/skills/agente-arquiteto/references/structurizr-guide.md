# Guia de Modelagem e Validação — Structurizr DSL

## 1. Fonte Única de Verdade (SSOT)

- **Modelo oficial único:** `docs/architecture/diagrams/c4/workspace.dsl`
- **Exportações Mermaid:** `docs/architecture/diagrams/exports/`
- Nunca manter arquivos `.dsl` paralelos fora de `docs/architecture/diagrams/c4/`.
- Nunca editar manualmente arquivos em `docs/architecture/diagrams/exports/` como substitutos do modelo DSL.

## 2. Níveis de Modelagem C4

- **C1 — System Context (obrigatório):** sistema principal, usuários/personas, sistemas externos e relacionamentos com descrição e tecnologia/protocolo.
- **C2 — Containers (obrigatório quando aplicável):** aplicações, APIs, bancos de dados, filas/brokers e integrações com tecnologia explícita.
- **C3 — Components (sob demanda):** módulos internos relevantes e suas interfaces/eventos. Gerar apenas quando agregar clareza estrutural (não apenas por volume).

## 3. Regras de Qualidade do DSL

Para passar tanto em `validate` quanto em `inspect`:
1. Definir escopo explícito no workspace (`configuration { scope softwaresystem }` ou `landscape`).
2. Fornecer descrição clara em todos os `person`, `softwareSystem`, `container` e `component`.
3. Especificar tecnologia/protocolo em todos os relacionamentos (`origem -> destino "Descrição" "Tecnologia"`).
4. Evitar elementos ou relacionamentos duplicados.
5. Não inventar componentes ou sistemas externos não respaldados por requisitos ou premissas declaradas.
6. Aplicar `styles` consistentes para distinguir `Person`, `Software System`, `External`, `Container`, `Component` e `Database`.

## 4. Execução Local (Windows)

Utilize o wrapper [structurizr.ps1](../scripts/structurizr.ps1), que resolve `STRUCTURIZR_WAR` (fallback: `C:\Tools\Structurizr\structurizr.war`) e aplica automaticamente a flag `--enable-final-field-mutation=ALL-UNNAMED` no Java 26+:

```powershell
# Verificar versão instalada
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-arquiteto/scripts/structurizr.ps1" -Action version

# Validar sintaxe e integridade (bloqueante)
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-arquiteto/scripts/structurizr.ps1" -Action validate

# Auditar completude e boas práticas (inspect)
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-arquiteto/scripts/structurizr.ps1" -Action inspect

# Exportar visões para Mermaid
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-arquiteto/scripts/structurizr.ps1" -Action export

# Pipeline completo: version + validate + inspect + export
powershell -ExecutionPolicy Bypass -File ".agents/skills/agente-arquiteto/scripts/structurizr.ps1" -Action all
```

## 5. Política de Tratamento de Resultados

- **`validate` falhou (exit code != 0):** corrigir obrigatoriamente o DSL e revalidar antes de exportar.
- **`inspect` reportou apontamentos (exit code != 0):**
  - Corrigir imediatamente lacunas objetivas que não exijam inventar requisitos (ex.: `workspace.scope`, descrições/tecnologias conhecidas).
  - Apontamentos estruturais opcionais (ex.: `!docs` / `!adrs` quando os documentos não seguem o formato esperado pelo parser do Structurizr) devem ser registrados explicitamente em **Pendências**.
- **Structurizr ou Java indisponível:** informar a indisponibilidade, não inventar resultado e classificar a validação como `Pendente`.
