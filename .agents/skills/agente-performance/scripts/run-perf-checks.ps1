[CmdletBinding()]
param(
    [ValidateSet("env", "budgets", "k6", "lighthouse", "all")]
    [string]$Action = "all",

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Run-EnvCheck {
    Write-Host "=== Performance: Ambiente e Ferramentas (env) ==="
    foreach ($t in @("node", "docker", "k6", "lighthouse")) {
        $cmd = Get-Command $t -ErrorAction SilentlyContinue
        if ($cmd) {
            Write-Host "[OK]   $t : disponivel ($($cmd.Source))"
        } else {
            Write-Host "[PEND] $t : nao instalado localmente (testes correspondentes ficarao Pendentes ate instalacao ou CI)"
        }
    }
    Write-Host ""
    return 0
}

function Run-BudgetsCheck {
    Write-Host "=== Performance: Validacao de Budgets (budgets) ==="
    $budgetPath = Join-Path $RepoRoot "docs/performance/performance-budgets.json"
    if (-not (Test-Path -LiteralPath $budgetPath)) {
        Write-Host "[FAIL] docs/performance/performance-budgets.json ausente."
        Write-Host ""
        return 1
    }
    try {
        $b = Get-Content -LiteralPath $budgetPath -Raw | ConvertFrom-Json
        Write-Host "[OK]   Budgets JSON valido (frontend LCP<=$($b.frontend.lcpMs)ms, backend P95<=$($b.backend.p95Ms)ms, status=$($b.status))."
        Write-Host ""
        return 0
    } catch {
        Write-Host "[FAIL] JSON invalido em docs/performance/performance-budgets.json: $($_.Exception.Message)"
        Write-Host ""
        return 1
    }
}

function Run-K6Check {
    Write-Host "=== Performance: Testes de Carga k6 OSS (k6) ==="
    $perfDir = Join-Path $RepoRoot "tests/performance"
    $scripts = if (Test-Path -LiteralPath $perfDir) {
        Get-ChildItem -Path $perfDir -Recurse -Filter "*.js" -ErrorAction SilentlyContinue
    } else { @() }

    if ($scripts.Count -eq 0) {
        Write-Host "[N/A]  Nenhum script k6 (*.js) encontrado em tests/performance/ (pre-codigo)."
        Write-Host ""
        return 0
    }
    if (-not (Get-Command k6 -ErrorAction SilentlyContinue)) {
        Write-Host "[PEND] Scripts k6 presentes ($($scripts.Count)), mas CLI 'k6' nao instalada no PATH."
        Write-Host ""
        return 0
    }
    Write-Host "[INFO] Scripts k6 encontrados ($($scripts.Count)) e CLI k6 pronta para execucao sob alvo ativo."
    Write-Host ""
    return 0
}

function Run-LighthouseCheck {
    Write-Host "=== Performance: Auditoria Frontend Lighthouse (lighthouse) ==="
    $hasWeb = Test-Path -LiteralPath (Join-Path $RepoRoot "apps/web/package.json")
    if (-not $hasWeb) {
        Write-Host "[N/A]  apps/web/package.json ausente (pre-codigo frontend)."
        Write-Host ""
        return 0
    }
    if (-not (Get-Command lighthouse -ErrorAction SilentlyContinue)) {
        Write-Host "[PEND] Frontend presente, mas CLI 'lighthouse' nao instalada no PATH."
        Write-Host ""
        return 0
    }
    Write-Host "[INFO] Lighthouse CLI pronta para auditoria contra URL local/staging."
    Write-Host ""
    return 0
}

$code = 0
switch ($Action) {
    "env"        { $code = Run-EnvCheck }
    "budgets"    { $code = Run-BudgetsCheck }
    "k6"         { $code = Run-K6Check }
    "lighthouse" { $code = Run-LighthouseCheck }
    "all" {
        $c1 = Run-EnvCheck
        $c2 = Run-BudgetsCheck
        $c3 = Run-K6Check
        $c4 = Run-LighthouseCheck
        if (($c1 -ne 0) -or ($c2 -ne 0) -or ($c3 -ne 0) -or ($c4 -ne 0)) {
            Write-Host "Resultado final Performance: FALHOU"
            $code = 1
        } else {
            Write-Host "Resultado final Performance: VALIDADO (verificar itens [PEND]/[N/A] acima)"
            $code = 0
        }
    }
}
exit $code
