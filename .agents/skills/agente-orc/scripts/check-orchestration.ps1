[CmdletBinding()]
param(
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

Write-Host "=== Auditoria de Orquestracao (agente-orc) ==="
Write-Host "Workspace: $RepoRoot"
Write-Host ""

$hasFailure = $false

# 1. Skills ativas descobertas em .agents/skills/
$skillsDir = Join-Path $RepoRoot ".agents/skills"
if (Test-Path -LiteralPath $skillsDir) {
    $skills = Get-ChildItem -Path $skillsDir -Directory | Where-Object {
        Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md")
    } | Sort-Object Name
    Write-Host "[OK] Skills ativas encontradas ($($skills.Count)):"
    foreach ($s in $skills) {
        Write-Host "  - $($s.Name)"
    }
} else {
    Write-Host "[FAIL] Diretorio .agents/skills nao encontrado."
    $hasFailure = $true
}
Write-Host ""

# 2. Arquivos de governanca obrigatorios
$requiredDocs = @(
    "AGENTS.md",
    ".agents/rules/arquitetura.md",
    ".agents/rules/governanca-multiagente.md",
    ".agents/schemas/agent-message.schema.json",
    "docs/agents/catalogo-agentes.md",
    "docs/agents/protocolo-handoff.md",
    "docs/agents/protocolo-comunicacao.md",
    "docs/agents/mcp-base-policy.md",
    "docs/agents/estrategia-contexto-memoria-rag.md",
    "docs/memory/global-memory.md",
    "docs/memory/decisions-log.md"
)
$missingDocs = @()
foreach ($rel in $requiredDocs) {
    if (-not (Test-Path -LiteralPath (Join-Path $RepoRoot $rel))) {
        $missingDocs += $rel
    }
}
if ($missingDocs.Count -eq 0) {
    Write-Host "[OK] Artefatos de governanca obrigatorios presentes ($($requiredDocs.Count)/$($requiredDocs.Count))."
} else {
    Write-Host "[FAIL] Artefatos de governanca ausentes:"
    $missingDocs | ForEach-Object { Write-Host "  - $_" }
    $hasFailure = $true
}
Write-Host ""

# 3. Validacao de links relativos em documentos ativos (exclui templates com placeholders)
$docFiles = @()
if (Test-Path -LiteralPath (Join-Path $RepoRoot "AGENTS.md")) {
    $docFiles += Get-Item -LiteralPath (Join-Path $RepoRoot "AGENTS.md")
}
foreach ($folder in @(".agents/rules", ".agents/skills", "docs/agents", "docs/memory", "docs/orchestration")) {
    $full = Join-Path $RepoRoot $folder
    if (Test-Path -LiteralPath $full) {
        $docFiles += Get-ChildItem -Path $full -Recurse -Filter "*.md" | Where-Object {
            $_.FullName -notmatch '[\\/]resources[\\/]templates[\\/]'
        }
    }
}

$brokenLinks = @()
foreach ($f in $docFiles) {
    $content = Get-Content -LiteralPath $f.FullName -Raw
    if ([string]::IsNullOrWhiteSpace($content)) { continue }
    $matches = [regex]::Matches($content, '\[[^\]]+\]\(([^)#]+)(?:#[^)]+)?\)')
    foreach ($m in $matches) {
        $target = $m.Groups[1].Value.Trim()
        if ($target -match '^(https?:|mailto:|file:)' -or $target -match '<[^>]+>') { continue }
        $resolved = Join-Path $f.DirectoryName $target
        if (-not (Test-Path -LiteralPath $resolved)) {
            $relSrc = [regex]::Replace($f.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
            $brokenLinks += "$relSrc -> $target"
        }
    }
}

if ($brokenLinks.Count -eq 0) {
    Write-Host "[OK] Links internos validados ($($docFiles.Count) arquivos verificados, 0 links quebrados)."
} else {
    Write-Host "[FAIL] Links internos quebrados encontrados ($($brokenLinks.Count)):"
    $brokenLinks | ForEach-Object { Write-Host "  - $_" }
    $hasFailure = $true
}
Write-Host ""

# 4. Status de handoffs
$handoffDirs = @(
    (Join-Path $RepoRoot "docs/orchestration/handoffs"),
    (Join-Path $RepoRoot "docs/architecture/handoff")
)
$handoffs = @()
foreach ($hd in $handoffDirs) {
    if (Test-Path -LiteralPath $hd) {
        $handoffs += Get-ChildItem -Path $hd -Filter "*.md" -ErrorAction SilentlyContinue
    }
}
if ($handoffs.Count -eq 0) {
    Write-Host "[INFO] Nenhum handoff ativo registrado ainda."
} else {
    Write-Host "[INFO] Handoffs encontrados ($($handoffs.Count)):"
    foreach ($h in $handoffs) {
        $statusLine = Select-String -Path $h.FullName -Pattern "^\-\s+\*\*Status:\*\*|^status:" | Select-Object -First 1
        $statusText = if ($statusLine) { $statusLine.Line.Trim() } else { "Status nao identificado" }
        Write-Host "  - $($h.Name): $statusText"
    }
}
Write-Host ""

# 5. Estado do Monorepo Turborepo e CI
$hasPackageJson = Test-Path -LiteralPath (Join-Path $RepoRoot "package.json")
$hasTurboJson = Test-Path -LiteralPath (Join-Path $RepoRoot "turbo.json")
$workflowDir = Join-Path $RepoRoot ".github/workflows"
$workflows = if (Test-Path -LiteralPath $workflowDir) {
    Get-ChildItem -Path $workflowDir -Filter "*.yml" -ErrorAction SilentlyContinue
} else { @() }

if ($hasPackageJson -and $hasTurboJson) {
    Write-Host "[OK] Monorepo Turborepo inicializado (package.json + turbo.json)."
} else {
    Write-Host "[INFO] Monorepo Turborepo: Pendente / Pre-Onda 2 (package.json=$hasPackageJson, turbo.json=$hasTurboJson)."
}

if ($workflows.Count -gt 0) {
    Write-Host "[OK] Workflows GitHub Actions encontrados ($($workflows.Count)):"
    $workflows | ForEach-Object { Write-Host "  - $($_.Name)" }
} else {
    Write-Host "[WARN] Nenhum workflow encontrado em .github/workflows/."
}
Write-Host ""

if ($hasFailure) {
    Write-Host "Resultado final: FALHOU"
    exit 1
} else {
    Write-Host "Resultado final: VALIDADO"
    exit 0
}
