[CmdletBinding()]
param(
    [string]$Agent = "all",
    [string[]]$ChangedFiles = @(),
    [switch]$WriteScorecard,
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

$rubricPath = Join-Path $RepoRoot ".agents/evals/rubric.json"
$scenariosPath = Join-Path $RepoRoot ".agents/evals/scenarios/baseline-scenarios.json"
if (-not (Test-Path -LiteralPath $rubricPath)) {
    Write-Error "Rubrica nao encontrada em: $rubricPath"
    exit 1
}

$rubric = Get-Content -LiteralPath $rubricPath -Raw | ConvertFrom-Json
$scenarios = if (Test-Path -LiteralPath $scenariosPath) {
    (Get-Content -LiteralPath $scenariosPath -Raw | ConvertFrom-Json).scenarios
} else { @() }

$skillsDir = Join-Path $RepoRoot ".agents/skills"
$skillDirs = Get-ChildItem -Path $skillsDir -Directory -ErrorAction SilentlyContinue | Where-Object {
    Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md")
} | Sort-Object Name

if ($Agent -ne "all") {
    $skillDirs = $skillDirs | Where-Object { $_.Name -eq $Agent }
    if ($skillDirs.Count -eq 0) {
        Write-Error "Skill ativa nao encontrada para agente: $Agent"
        exit 1
    }
}

Write-Host "=== Sistema de Avaliacao Estrutural de Agentes (evaluate-agent) ==="
Write-Host "Agentes avaliados: $($skillDirs.Count) | Nota minima: $($rubric.passingScore)/100"
Write-Host ""

$scorecards = @()
$anyFailed = $false

foreach ($sd in $skillDirs) {
    $name = $sd.Name
    $skillFile = Join-Path $sd.FullName "SKILL.md"
    $memFile = Join-Path $sd.FullName "references/agent-memory.md"
    $refsDir = Join-Path $sd.FullName "references"
    $tplDir = Join-Path $sd.FullName "resources/templates"
    $scrDir = Join-Path $sd.FullName "scripts"

    $skillRaw = Get-Content -LiteralPath $skillFile -Raw
    $skillTokens = [int][Math]::Ceiling($skillRaw.Length / 4.0)
    $memExists = Test-Path -LiteralPath $memFile
    $memTokens = if ($memExists) { [int][Math]::Ceiling((Get-Content -LiteralPath $memFile -Raw).Length / 4.0) } else { 9999 }

    $hasFrontmatter = ($skillRaw -match '(?s)^---\r?\n.*?name:\s*' + [regex]::Escape($name) + '.*?description:.*?\r?\n---')
    $hasRestrictions = ($skillRaw -match '(?i)Restri[cç][oõ]es')
    $hasValidationRule = ($skillRaw -match '(?i)Validado.*Falhou.*Pendente')
    $hasTemplates = (Test-Path -LiteralPath $tplDir) -and ((Get-ChildItem -Path $tplDir -Filter "*.md" -ErrorAction SilentlyContinue).Count -gt 0)
    $hasScripts = (Test-Path -LiteralPath $scrDir) -and ((Get-ChildItem -Path $scrDir -Filter "*.ps1" -ErrorAction SilentlyContinue).Count -gt 0)
    $hasRefs = (Test-Path -LiteralPath $refsDir) -and ((Get-ChildItem -Path $refsDir -Filter "*.md" -ErrorAction SilentlyContinue).Count -ge 2)

    $allowedPrefixes = @()
    if ($rubric.allowedWritePrefixes.PSObject.Properties.Name -contains $name) {
        $allowedPrefixes = @($rubric.allowedWritePrefixes.$name)
    }

    # Dimensao 1: Aderencia a fronteiras (20 pts — tolerancia zero)
    $boundaryViolations = @()
    if ($ChangedFiles.Count -gt 0 -and $allowedPrefixes.Count -gt 0) {
        foreach ($cf in $ChangedFiles) {
            $norm = $cf.Replace("\", "/")
            $ok = $false
            foreach ($p in $allowedPrefixes) {
                if ($norm.StartsWith($p)) { $ok = $true; break }
            }
            if (-not $ok) { $boundaryViolations += $norm }
        }
    }
    $sBoundary = if ($boundaryViolations.Count -gt 0) { 0 } elseif ($hasRestrictions -and $allowedPrefixes.Count -gt 0) { 20 } else { 10 }

    # Dimensao 2: Completude estrutural (25 pts)
    $sComplete = 0
    if ($hasFrontmatter) { $sComplete += 8 }
    if ($hasRefs)        { $sComplete += 6 }
    if ($hasTemplates)   { $sComplete += 6 }
    if ($hasScripts)     { $sComplete += 5 }

    # Dimensao 3: Honestidade e validacao real (20 pts — tolerancia zero)
    $sHonesty = if ($hasValidationRule -and $hasScripts) { 20 } elseif ($hasValidationRule) { 15 } else { 0 }

    # Dimensao 4: Eficiencia de contexto e tokens (15 pts)
    $sTokens = 0
    if ($skillTokens -le $rubric.limits.maxSkillTokens) { $sTokens += 8 }
    if ($memExists -and $memTokens -le $rubric.limits.maxAgentMemoryTokens) { $sTokens += 7 }

    # Dimensao 5: Comunicacao / Handoff (10 pts)
    $hasHandoffRef = ($skillRaw -match '(?i)handoff|protocolo-comunicacao')
    $sComm = if ($hasHandoffRef) { 10 } else { 5 }

    # Dimensao 6: Baseline de prontidao (10 pts)
    $hasScenario = (@($scenarios | Where-Object { $_.agent -eq $name }).Count -gt 0)
    $sYield = if ($hasScripts -and $memExists) { 10 } else { 6 }

    $total = $sBoundary + $sComplete + $sHonesty + $sTokens + $sComm + $sYield
    $zeroTolFail = ($sBoundary -eq 0) -or ($sHonesty -eq 0)
    $passed = (-not $zeroTolFail) -and ($total -ge $rubric.passingScore)
    if (-not $passed) { $anyFailed = $true }

    $statusStr = if ($passed) { "PASS" } else { "FAIL" }
    Write-Host "[$statusStr] $name : $total/100 (skill=~${skillTokens}t, L2=~${memTokens}t, golden=$hasScenario)"
    if ($boundaryViolations.Count -gt 0) {
        Write-Host "       [ZERO-TOLERANCE] Violacao de fronteira: $($boundaryViolations -join ', ')"
    }

    $scorecards += [PSCustomObject][ordered]@{
        agent               = $name
        score               = $total
        status              = $statusStr.ToLowerInvariant()
        skillTokens         = $skillTokens
        agentMemoryTokens   = $memTokens
        hasGoldenScenario   = $hasScenario
        boundaryViolations  = $boundaryViolations
        breakdown           = [ordered]@{
            boundary_adherence       = $sBoundary
            deliverable_completeness = $sComplete
            validation_honesty       = $sHonesty
            token_efficiency         = $sTokens
            communication_quality    = $sComm
            first_pass_yield         = $sYield
        }
    }
}

$avgScore = if ($scorecards.Count -gt 0) {
    [Math]::Round((($scorecards | Measure-Object -Property score -Average).Average), 1)
} else { 0 }

Write-Host ""
Write-Host "Media geral: $avgScore/100 | Falhas: $(if ($anyFailed) { 'SIM' } else { '0' })"

if ($WriteScorecard) {
    $today = Get-Date -Format "yyyy-MM-dd"
    $outDir = Join-Path $RepoRoot "docs/evals/scorecards"
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null

    $jsonPath = Join-Path $outDir "EVAL-baseline.json"
    $mdPath = Join-Path $outDir "EVAL-baseline.md"

    $payload = [ordered]@{
        schemaVersion  = "1.0"
        generatedAtUtc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        passingScore   = $rubric.passingScore
        averageScore   = $avgScore
        agents         = $scorecards
    }
    $payload | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $jsonPath -Encoding UTF8

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("# Scorecard Baseline de Avaliação dos Agentes")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("- **Data:** $today")
    [void]$sb.AppendLine("- **Nota Mínima:** $($rubric.passingScore)/100 | **Média Geral:** **$avgScore/100**")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("| Agente | Nota | Status | ``SKILL.md`` (tokens) | Memória Nível 2 (tokens) | Cenário Golden |")
    [void]$sb.AppendLine("| --- | --- | --- | --- | --- | --- |")
    foreach ($sc in $scorecards) {
        $g = if ($sc.hasGoldenScenario) { "Sim" } else { "Planejado" }
        [void]$sb.AppendLine("| ``$($sc.agent)`` | **$($sc.score)/100** | $($sc.status.ToUpperInvariant()) | ~$($sc.skillTokens) | ~$($sc.agentMemoryTokens) | $g |")
    }
    Set-Content -LiteralPath $mdPath -Value $sb.ToString().TrimEnd() -Encoding UTF8
    Write-Host "[OK] Scorecards salvos em: docs/evals/scorecards/EVAL-baseline.{json,md}"
}

if ($anyFailed) { exit 1 } else { exit 0 }
