[CmdletBinding()]
param(
    [string]$ProposalPath,
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

Write-Host "=== Validador de Aprendizagem Continua Controlada (4 Guardrails) ==="

$proposalsDir = Join-Path $RepoRoot "docs/memory/learning/proposals"
$files = @()

if (-not [string]::IsNullOrWhiteSpace($ProposalPath)) {
    $resolved = if ([System.IO.Path]::IsPathRooted($ProposalPath)) { $ProposalPath } else { Join-Path $RepoRoot $ProposalPath }
    if (-not (Test-Path -LiteralPath $resolved)) {
        Write-Error "Proposta nao encontrada: $resolved"
        exit 1
    }
    $files += Get-Item -LiteralPath $resolved
} elseif (Test-Path -LiteralPath $proposalsDir) {
    $files += Get-ChildItem -Path $proposalsDir -Filter "LPROP-*.md" -ErrorAction SilentlyContinue
}

if ($files.Count -eq 0) {
    Write-Host "[N/A]  Nenhuma proposta LPROP-*.md pendente em docs/memory/learning/proposals/."
    Write-Host "Resultado final Guardrails: VALIDADO (0 propostas pendentes)"
    exit 0
}

$validReviewers = @("agente-review", "agente-arquiteto", "agente-governance", "human")
$globalProtectedPaths = @("AGENTS.md", ".agents/rules/", "docs/memory/global-memory.md")
$overallFailed = $false

foreach ($f in $files) {
    $rel = [regex]::Replace($f.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
    Write-Host "--- Avaliando: $rel ---"
    $raw = Get-Content -LiteralPath $f.FullName -Raw
    if ($raw -notmatch '(?s)^---\r?\n(.*?)\r?\n---') {
        Write-Host "[FAIL] Frontmatter YAML obrigatorio ausente."
        $overallFailed = $true
        continue
    }

    $kv = @{}
    $evidenceRefs = @()
    $inEvidence = $false

    foreach ($line in ($Matches[1] -split "`r?`n")) {
        if ($line -match '^\s*#' -or [string]::IsNullOrWhiteSpace($line)) { continue }
        if ($inEvidence -and $line -match '^\s*-\s+(.+)$') {
            $evidenceRefs += $Matches[1].Trim().Trim('"').Trim("'")
            continue
        }
        $inEvidence = $false
        if ($line -match '^([a-zA-Z0-9_]+):\s*(.*)$') {
            $k = $Matches[1].Trim()
            $v = $Matches[2].Trim()
            $v = ($v -replace '\s+#.*$', '').Trim().Trim('"').Trim("'")
            if ($k -eq "evidence_refs" -and [string]::IsNullOrEmpty($v)) {
                $inEvidence = $true
            } else {
                $kv[$k] = $v
            }
        }
    }

    $errs = @()

    # GUARDRAIL 1: Evidencia real de funcionamento da solucao
    if ($evidenceRefs.Count -eq 0) {
        $errs += "[G1-EVIDENCIA] Nenhuma evidencia listada em evidence_refs."
    } else {
        foreach ($ev in $evidenceRefs) {
            $evFull = Join-Path $RepoRoot $ev
            if (-not (Test-Path -LiteralPath $evFull)) {
                $errs += "[G1-EVIDENCIA] Evidencia inexistente no repositorio: $ev"
            }
        }
    }

    # GUARDRAIL 2: Validacao tecnica
    if ($kv["quality_gates_passed"] -ne "true") {
        $errs += "[G2-VALIDACAO] quality_gates_passed deve ser 'true' (atual: '$($kv["quality_gates_passed"])')."
    }
    if (-not $kv.ContainsKey("technical_reviewer") -or ($validReviewers -notcontains $kv["technical_reviewer"])) {
        $errs += "[G2-VALIDACAO] technical_reviewer invalido ou ausente (permitidos: $($validReviewers -join ', '))."
    }

    # GUARDRAIL 3: Ausencia de conflito
    if ($kv["conflict_check_status"] -ne "no_conflict") {
        $errs += "[G3-CONFLITO] conflict_check_status deve ser 'no_conflict' (atual: '$($kv["conflict_check_status"])')."
    }

    # GUARDRAIL 4: Aprovacao humana obrigatoria para regras globais / Nivel 1
    $targetScope = $kv["target_scope"]
    $targetFile = ($kv["target_file"] -replace '\\', '/')
    $touchesGlobal = ($targetScope -in @("global_rule", "level1_memory"))
    foreach ($gp in $globalProtectedPaths) {
        if ($targetFile -eq $gp -or $targetFile.StartsWith($gp)) {
            $touchesGlobal = $true
        }
    }

    if ($touchesGlobal) {
        if ($kv["human_approval_status"] -ne "approved") {
            $errs += "[G4-APROVACAO-GLOBAL] Alteracao em regra global/Nivel 1 ($targetFile) BLOQUEADA sem human_approval_status='approved'."
        }
        if ([string]::IsNullOrWhiteSpace($kv["approved_by"]) -or [string]::IsNullOrWhiteSpace($kv["approved_at"])) {
            $errs += "[G4-APROVACAO-GLOBAL] Campos approved_by e approved_at sao obrigatorios para regras globais."
        }
    }

    if ($errs.Count -eq 0) {
        Write-Host "[PASS] Proposta aprovada em todos os 4 Guardrails (pronta para promocao controlada)."
    } else {
        Write-Host "[FAIL] Proposta BLOQUEADA ($($errs.Count) guardrail(s) nao atendidos):"
        $errs | ForEach-Object { Write-Host "  - $_" }
        $overallFailed = $true
    }
    Write-Host ""
}

if ($overallFailed) {
    Write-Host "Resultado final Guardrails: BLOQUEADO"
    exit 1
} else {
    Write-Host "Resultado final Guardrails: VALIDADO"
    exit 0
}
