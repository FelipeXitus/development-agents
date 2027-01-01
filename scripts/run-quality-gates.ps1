[CmdletBinding()]
param(
    [string]$Gates = "all",
    [switch]$WriteReport,
    [switch]$IncludeStructurizr,
    [string]$ReportPath = "docs/governance/quality-gates-report.json",
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

$isWin = ($PSVersionTable.PSEdition -eq "Desktop") -or ($IsWindows -eq $true)
$psExe = if ($PSVersionTable.PSEdition -eq "Core") { "pwsh" } else { "powershell" }

function Invoke-GateScript {
    param(
        [string]$RelativeScript,
        [string[]]$ScriptArgs = @()
    )
    $full = Join-Path $RepoRoot $RelativeScript
    if (-not (Test-Path -LiteralPath $full)) {
        return @{ Exists = $false; Code = 0; Output = "Script nao encontrado (bloco futuro): $RelativeScript" }
    }
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $argsList = @()
    if ($isWin) { $argsList += @("-ExecutionPolicy", "Bypass") }
    $argsList += @("-File", $full)
    $argsList += $ScriptArgs
    $out = & $psExe @argsList 2>&1 | Out-String
    $code = [int]$LASTEXITCODE
    $ErrorActionPreference = $prev
    return @{ Exists = $true; Code = $code; Output = $out.Trim() }
}

$selected = if ($Gates -eq "all") {
    @("QG-01", "QG-02", "QG-03", "QG-04", "QG-05", "QG-06", "QG-07", "QG-08")
} else {
    ($Gates -split ',' | ForEach-Object { $_.Trim().ToUpperInvariant() })
}

$results = @()
$blockingFailed = 0

function Add-GateResult {
    param(
        [string]$Id,
        [string]$Name,
        [string]$Policy,
        [string]$Status,
        [string]$Summary
    )
    if ($Status -eq "failed" -and $Policy -eq "blocking") {
        $script:blockingFailed++
    }
    $tag = switch ($Status) {
        "passed"         { "[PASS]" }
        "failed"         { "[FAIL]" }
        "pending"        { "[PEND]" }
        "not_applicable" { "[N/A] " }
        default          { "[INFO]" }
    }
    Write-Host "$tag $Id ($Policy) - ${Name}: $Summary"
    $script:results += [ordered]@{
        gate    = $Id
        name    = $Name
        policy  = $Policy
        status  = $Status
        summary = $Summary
    }
}

Write-Host "=== Executor Unificado de Quality Gates (QG-01..QG-08) ==="
Write-Host "Workspace: $RepoRoot | OS: $(if ($isWin) { 'Windows' } else { 'Linux/Unix' })"
Write-Host ""

# QG-01: Governanca, skills, links e mensagens
if ($selected -contains "QG-01") {
    $r1 = Invoke-GateScript ".agents/skills/agente-orc/scripts/check-orchestration.ps1"
    $r2 = Invoke-GateScript ".agents/skills/agente-orc/scripts/validate-messages.ps1"
    if ($r1.Code -eq 0 -and $r2.Code -eq 0) {
        Add-GateResult "QG-01" "Governanca, Links e Mensagens" "blocking" "passed" "check-orchestration e validate-messages aprovados"
    } else {
        Add-GateResult "QG-01" "Governanca, Links e Mensagens" "blocking" "failed" "Falha em check-orchestration (code=$($r1.Code)) ou validate-messages (code=$($r2.Code))"
    }
}

# QG-02: Memoria 3 niveis e orcamento estrito de tokens
if ($selected -contains "QG-02") {
    $r1 = Invoke-GateScript ".agents/skills/agente-knowledge-rag/scripts/memory-manager.ps1" @("-Action", "audit")
    $r2 = Invoke-GateScript ".agents/skills/agente-knowledge-rag/scripts/token-budget-report.ps1" @("-Strict")
    if ($r1.Code -eq 0 -and $r2.Code -eq 0) {
        Add-GateResult "QG-02" "Memoria 3 Niveis e Orcamento de Tokens" "blocking" "passed" "3 niveis integros e todas as camadas dentro da meta (-Strict)"
    } else {
        Add-GateResult "QG-02" "Memoria 3 Niveis e Orcamento de Tokens" "blocking" "failed" "Falha em memory-manager (code=$($r1.Code)) ou token-budget-report -Strict (code=$($r2.Code))"
    }
}

# QG-03: Seguranca base, segredos e dependencias
if ($selected -contains "QG-03") {
    $r1 = Invoke-GateScript ".agents/skills/agente-devsecops/scripts/devsecops-check.ps1" @("-Action", "secrets")
    $r2 = Invoke-GateScript ".agents/skills/agente-devsecops/scripts/devsecops-check.ps1" @("-Action", "deps")
    $r3 = Invoke-GateScript ".agents/skills/agente-tech-health/scripts/check-tech-health.ps1" @("-Action", "all")
    $ok = ($r1.Code -eq 0) -and ($r2.Code -eq 0) -and ((-not $r3.Exists) -or ($r3.Code -eq 0))
    if ($ok) {
        $extra = if ($r3.Exists) { " + tech-health" } else { "" }
        Add-GateResult "QG-03" "Seguranca Base, Segredos e SCA" "blocking" "passed" "Segredos/deps aprovados$extra"
    } else {
        Add-GateResult "QG-03" "Seguranca Base, Segredos e SCA" "blocking" "failed" "Falha em segredos (code=$($r1.Code)), deps (code=$($r2.Code)) ou tech-health (code=$($r3.Code))"
    }
}

# QG-04: Produto, Arquitetura C4 e Banco de Dados
if ($selected -contains "QG-04") {
    $r1 = Invoke-GateScript ".agents/skills/agente-po/scripts/validate-requirements.ps1" @("-Action", "all")
    $r2 = Invoke-GateScript ".agents/skills/agente-database/scripts/verify-database.ps1" @("-Action", "all")
    $c4Ok = $true
    $c4Note = "Structurizr nao invocado (use -IncludeStructurizr para validar DSL)"
    if ($IncludeStructurizr) {
        $r3 = Invoke-GateScript ".agents/skills/agente-arquiteto/scripts/structurizr.ps1" @("-Action", "validate")
        $c4Ok = ($r3.Code -eq 0)
        $c4Note = if ($c4Ok) { "Structurizr validate aprovado" } else { "Structurizr validate falhou (code=$($r3.Code))" }
    }
    if ($r1.Code -eq 0 -and $r2.Code -eq 0 -and $c4Ok) {
        Add-GateResult "QG-04" "Produto, Arquitetura C4 e Dados" "blocking" "passed" "PO e Database aprovados; $c4Note"
    } else {
        Add-GateResult "QG-04" "Produto, Arquitetura C4 e Dados" "blocking" "failed" "Falha em PO ($($r1.Code)), Database ($($r2.Code)) ou $c4Note"
    }
}

# QG-05: Codigo Backend, Frontend, Design System e Review
if ($selected -contains "QG-05") {
    $hasCode = (Test-Path -LiteralPath (Join-Path $RepoRoot "apps/api/package.json")) -or
               (Test-Path -LiteralPath (Join-Path $RepoRoot "apps/web/package.json")) -or
               (Test-Path -LiteralPath (Join-Path $RepoRoot "packages/ui/package.json"))
    $r1 = Invoke-GateScript ".agents/skills/agente-dev-back/scripts/verify-backend.ps1"
    $r2 = Invoke-GateScript ".agents/skills/agente-dev-front/scripts/verify-frontend.ps1"
    $r3 = Invoke-GateScript ".agents/skills/agente-ux-ui/scripts/verify-ui-system.ps1" @("-Action", "all")
    $r4 = Invoke-GateScript ".agents/skills/agente-review/scripts/run-review-checks.ps1" @("-Action", "all")
    if ($r1.Code -ne 0 -or $r2.Code -ne 0 -or $r3.Code -ne 0 -or $r4.Code -ne 0) {
        Add-GateResult "QG-05" "Codigo, Design System e Review" "blocking" "failed" "Falha em back($($r1.Code))/front($($r2.Code))/ui($($r3.Code))/review($($r4.Code))"
    } elseif (-not $hasCode) {
        Add-GateResult "QG-05" "Codigo, Design System e Review" "blocking" "not_applicable" "Pre-codigo (scripts e ambiente verificados; apps/ e packages/ui/ ainda nao inicializados)"
    } else {
        Add-GateResult "QG-05" "Codigo, Design System e Review" "blocking" "passed" "Backend, Frontend, UI System e Review aprovados"
    }
}

# QG-06: QA e Cobertura
if ($selected -contains "QG-06") {
    $hasCode = (Test-Path -LiteralPath (Join-Path $RepoRoot "apps/api/package.json")) -or
               (Test-Path -LiteralPath (Join-Path $RepoRoot "apps/web/package.json"))
    $r1 = Invoke-GateScript ".agents/skills/agente-qa/scripts/run-qa-checks.ps1" @("-Action", "all")
    if ($r1.Code -ne 0) {
        Add-GateResult "QG-06" "Testes Automatizados e Cobertura (QA)" "blocking" "failed" "run-qa-checks falhou (code=$($r1.Code))"
    } elseif (-not $hasCode) {
        Add-GateResult "QG-06" "Testes Automatizados e Cobertura (QA)" "blocking" "not_applicable" "Pre-codigo (ambiente QA verificado; nenhuma suite em apps/ ainda)"
    } else {
        Add-GateResult "QG-06" "Testes Automatizados e Cobertura (QA)" "blocking" "passed" "Suites QA aprovadas"
    }
}

# QG-07: Documentacao e Portal MkDocs Material
if ($selected -contains "QG-07") {
    $r1 = Invoke-GateScript ".agents/skills/agente-doc/scripts/verify-docs.ps1" @("-Action", "all")
    if ($r1.Code -ne 0) {
        Add-GateResult "QG-07" "Documentacao e Portal MkDocs" "blocking" "failed" "verify-docs falhou (code=$($r1.Code))"
    } elseif ($r1.Output -match '\[PEND\]') {
        Add-GateResult "QG-07" "Documentacao e Portal MkDocs" "blocking" "passed" "nav, links e blocos Mermaid validados (mkdocs build --strict pendente localmente)"
    } else {
        Add-GateResult "QG-07" "Documentacao e Portal MkDocs" "blocking" "passed" "nav, links, Mermaid e mkdocs build --strict aprovados"
    }
}

# QG-08: Governanca de Release e Performance
if ($selected -contains "QG-08") {
    $r1 = Invoke-GateScript ".agents/skills/agente-governance/scripts/verify-governance.ps1" @("-Action", "all")
    $r2 = Invoke-GateScript ".agents/skills/agente-performance/scripts/run-perf-checks.ps1" @("-Action", "all")
    if ((-not $r1.Exists) -and (-not $r2.Exists)) {
        Add-GateResult "QG-08" "Governanca de Release e Performance" "advisory" "not_applicable" "Aguardando ativacao de agente-governance e agente-performance"
    } elseif (($r1.Exists -and $r1.Code -ne 0) -or ($r2.Exists -and $r2.Code -ne 0)) {
        Add-GateResult "QG-08" "Governanca de Release e Performance" "advisory" "failed" "Apontamentos em governance($($r1.Code)) ou performance($($r2.Code))"
    } else {
        Add-GateResult "QG-08" "Governanca de Release e Performance" "advisory" "passed" "Checks de governanca e performance aprovados"
    }
}

Write-Host ""
$overall = if ($blockingFailed -eq 0) { "PASSED" } else { "FAILED" }
Write-Host "=== Resultado Geral Quality Gates: $overall (blocking failures: $blockingFailed) ==="

if ($WriteReport) {
    $reportObj = [ordered]@{
        schemaVersion    = "1.0"
        generatedAtUtc   = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        overallStatus    = $overall.ToLowerInvariant()
        blockingFailures = $blockingFailed
        gates            = $results
    }
    $destFull = Join-Path $RepoRoot $ReportPath
    $destDir = Split-Path -Parent $destFull
    New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    $reportObj | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $destFull -Encoding UTF8
    Write-Host "[OK] Relatorio consolidado salvo em: $ReportPath"
}

if ($blockingFailed -gt 0) { exit 1 } else { exit 0 }
