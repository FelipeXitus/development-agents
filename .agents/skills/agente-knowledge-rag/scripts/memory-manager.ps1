[CmdletBinding()]
param(
    [ValidateSet("create", "archive", "discard", "audit")]
    [string]$Action = "audit",

    [string]$TaskId,

    [string]$Title = "Tarefa",

    [string]$Agent = "agente-orc",

    [int]$TaskTtlDays = 7,

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

$activeDir = Join-Path $RepoRoot "docs/memory/tasks/active"
$archiveDir = Join-Path $RepoRoot "docs/memory/tasks/archive"
$templatePath = Join-Path $RepoRoot ".agents/templates/skill-blueprint/task-memory.template.md"

function Get-Slug {
    param([string]$Text)
    $s = $Text.ToLowerInvariant()
    $s = [regex]::Replace($s, '[^a-z0-9]+', '-')
    return $s.Trim('-')
}

function Normalize-TaskId {
    param([string]$Id)
    if ($Id -match '^TASK-') { return $Id.ToUpperInvariant() }
    return "TASK-$($Id.ToUpperInvariant())"
}

switch ($Action) {
    "create" {
        if ([string]::IsNullOrWhiteSpace($TaskId)) {
            Write-Error "Informe -TaskId (ex.: 001 ou TASK-001)."
            exit 1
        }
        if (-not (Test-Path -LiteralPath $templatePath)) {
            Write-Error "Template nao encontrado em: $templatePath"
            exit 1
        }
        New-Item -ItemType Directory -Path $activeDir -Force | Out-Null
        $normId = Normalize-TaskId $TaskId
        $slug = Get-Slug $Title
        if ([string]::IsNullOrWhiteSpace($slug)) { $slug = "tarefa" }
        $fileName = "$normId-$slug.md"
        $destPath = Join-Path $activeDir $fileName
        if (Test-Path -LiteralPath $destPath) {
            Write-Error "Memoria de tarefa ja existe: $destPath"
            exit 1
        }
        $today = Get-Date -Format "yyyy-MM-dd"
        $content = Get-Content -LiteralPath $templatePath -Raw
        $content = $content.Replace("TASK-<ID>: <Título Curto da Tarefa>", "${normId}: ${Title}")
        $content = $content.Replace("Ativa | Arquivada", "Ativa")
        $content = $content.Replace("AAAA-MM-DD", $today)
        $content = $content.Replace("<agente>", $Agent)
        $content = $content.Replace("TASK-<ID>", $normId)
        Set-Content -LiteralPath $destPath -Value $content -Encoding UTF8
        Write-Host "[OK] Memoria de tarefa (Nivel 3) criada: docs/memory/tasks/active/$fileName"
        exit 0
    }

    "archive" {
        if ([string]::IsNullOrWhiteSpace($TaskId)) {
            Write-Error "Informe -TaskId para arquivar."
            exit 1
        }
        $normId = Normalize-TaskId $TaskId
        $match = Get-ChildItem -Path $activeDir -Filter "$normId*.md" -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $match) {
            Write-Error "Nenhuma memoria ativa encontrada para $normId em $activeDir"
            exit 1
        }
        New-Item -ItemType Directory -Path $archiveDir -Force | Out-Null
        $today = Get-Date -Format "yyyy-MM-dd"
        $content = Get-Content -LiteralPath $match.FullName -Raw
        $content = [regex]::Replace($content, '(?m)^\- \*\*Status:\*\* .*$', "- **Status:** Arquivada ($today)")
        $destPath = Join-Path $archiveDir $match.Name
        Set-Content -LiteralPath $destPath -Value $content -Encoding UTF8
        Remove-Item -LiteralPath $match.FullName -Force
        Write-Host "[OK] Memoria de tarefa arquivada: docs/memory/tasks/archive/$($match.Name)"
        exit 0
    }

    "discard" {
        if ([string]::IsNullOrWhiteSpace($TaskId)) {
            Write-Error "Informe -TaskId para descartar."
            exit 1
        }
        $normId = Normalize-TaskId $TaskId
        $match = Get-ChildItem -Path $activeDir -Filter "$normId*.md" -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $match) {
            Write-Error "Nenhuma memoria ativa encontrada para $normId em $activeDir"
            exit 1
        }
        Remove-Item -LiteralPath $match.FullName -Force
        Write-Host "[OK] Memoria de tarefa efemera descartada: $($match.Name)"
        exit 0
    }

    "audit" {
        Write-Host "=== Auditoria de Memoria — 3 Niveis (agente-knowledge-rag) ==="
        $failed = $false

        $skillsDir = Join-Path $RepoRoot ".agents/skills"
        $skills = Get-ChildItem -Path $skillsDir -Directory -ErrorAction SilentlyContinue | Where-Object {
            Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md")
        } | Sort-Object Name

        # Nivel 1 — Memoria Global
        $globalMem = Join-Path $RepoRoot "docs/memory/global-memory.md"
        $decisionsLog = Join-Path $RepoRoot "docs/memory/decisions-log.md"
        $serenaMem = Join-Path $RepoRoot ".serena/memories/global_context.md"
        $kbIndex = Join-Path $RepoRoot "docs/knowledge/knowledge-index.json"

        if (Test-Path -LiteralPath $globalMem) {
            $lines = (Get-Content -LiteralPath $globalMem).Count
            $warn = if ($lines -gt 120) { " [WARN: excede 120 linhas — revisar contexto minimo]" } else { "" }
            Write-Host "[OK]   Nivel 1 (Global): docs/memory/global-memory.md ($lines linhas)$warn"
        } else {
            Write-Host "[FAIL] Nivel 1 (Global) ausente: docs/memory/global-memory.md"
            $failed = $true
        }

        if (Test-Path -LiteralPath $decisionsLog) {
            $logRows = (Select-String -Path $decisionsLog -Pattern '^\| 20\d\d-' -ErrorAction SilentlyContinue).Count
            $rotWarn = if ($logRows -gt 50) { " [WARN: >50 marcos — considerar rotacao/arquivamento]" } else { "" }
            Write-Host "[OK]   Nivel 1 (Log Persistente): docs/memory/decisions-log.md ($logRows marcos)$rotWarn"
        } else {
            Write-Host "[FAIL] Log persistente ausente: docs/memory/decisions-log.md"
            $failed = $true
        }

        if (Test-Path -LiteralPath $serenaMem) {
            $serenaRaw = Get-Content -LiteralPath $serenaMem -Raw
            $missingInSerena = @()
            foreach ($s in $skills) {
                if ($serenaRaw -notmatch [regex]::Escape($s.Name)) {
                    $missingInSerena += $s.Name
                }
            }
            if ($missingInSerena.Count -eq 0) {
                Write-Host "[OK]   Nivel 1 (Espelho Serena): sincronizado com $($skills.Count) skills ativas."
            } else {
                Write-Host "[WARN] Espelho Serena desatualizado (skills ausentes: $($missingInSerena -join ', '))."
            }
        } else {
            Write-Host "[WARN] Espelho Serena ausente: .serena/memories/global_context.md"
        }

        if (Test-Path -LiteralPath $kbIndex) {
            Write-Host "[OK]   Indice RAG local: docs/knowledge/knowledge-index.json"
        } else {
            Write-Host "[WARN] Indice RAG local ausente; execute build-knowledge-index.ps1"
        }

        # Nivel 2 — Memoria Especializada por skill ativa
        Write-Host ""
        Write-Host "Nivel 2 (Especializada por Agente Ativo):"
        foreach ($s in $skills) {
            $am = Join-Path $s.FullName "references/agent-memory.md"
            if (Test-Path -LiteralPath $am) {
                $cnt = (Get-Content -LiteralPath $am).Count
                $warnL2 = if ($cnt -gt 40) { " [WARN: >40 linhas]" } else { "" }
                Write-Host "  [OK]   $($s.Name): references/agent-memory.md ($cnt linhas)$warnL2"
            } else {
                Write-Host "  [FAIL] $($s.Name): references/agent-memory.md AUSENTE"
                $failed = $true
            }
        }

        # Nivel 3 — Memoria de Tarefa (Ativas, TTL e Arquivadas)
        $activeTasks = if (Test-Path -LiteralPath $activeDir) {
            Get-ChildItem -Path $activeDir -Filter "*.md" -ErrorAction SilentlyContinue
        } else { @() }
        $archivedTasks = if (Test-Path -LiteralPath $archiveDir) {
            Get-ChildItem -Path $archiveDir -Filter "*.md" -ErrorAction SilentlyContinue
        } else { @() }

        Write-Host ""
        Write-Host "Nivel 3 (Memoria de Tarefa — TTL ${TaskTtlDays}d):"
        Write-Host "  [INFO] Tarefas ativas    : $($activeTasks.Count)"
        Write-Host "  [INFO] Tarefas arquivadas: $($archivedTasks.Count)"
        if ($activeTasks.Count -gt 3) {
            Write-Host "  [WARN] Mais de 3 memorias de tarefa ativas; arquive ou descarte tarefas concluidas."
        }
        $now = Get-Date
        foreach ($at in $activeTasks) {
            $ageDays = [int](($now - $at.LastWriteTime).TotalDays)
            if ($ageDays -gt $TaskTtlDays) {
                Write-Host "  [WARN] Tarefa ativa expirada ($ageDays dias > TTL ${TaskTtlDays}d): $($at.Name)"
            }
        }
        Write-Host ""

        if ($failed) {
            Write-Host "Resultado final Memoria: FALHOU"
            exit 1
        } else {
            Write-Host "Resultado final Memoria: VALIDADO"
            exit 0
        }
    }
}
