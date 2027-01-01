[CmdletBinding()]
param(
    [ValidateSet("env", "unit", "api", "e2e", "all")]
    [string]$Action = "all",

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Invoke-QaCmd {
    param(
        [string]$Label,
        [string]$Exe,
        [string[]]$CmdArgs,
        [string]$WorkDir
    )
    Write-Host "--- $Label ---"
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    Push-Location $WorkDir
    try {
        & $Exe @CmdArgs 2>&1 | ForEach-Object { Write-Host "$_" }
        $code = [int]$LASTEXITCODE
    } finally {
        Pop-Location
        $ErrorActionPreference = $prev
    }
    Write-Host "ExitCode ($Label): $code"
    Write-Host ""
    return $code
}

$isWin = ($PSVersionTable.PSEdition -eq "Desktop") -or ($IsWindows -eq $true)
$npmExe = if ($isWin) { "npm.cmd" } else { "npm" }
$npxExe = if ($isWin) { "npx.cmd" } else { "npx" }

function Run-EnvCheck {
    Write-Host "=== QA: Ambiente e Ferramentas (env) ==="
    foreach ($t in @("node", $npmExe, $npxExe, "newman", "playwright")) {
        $cmd = Get-Command $t -ErrorAction SilentlyContinue
        if ($cmd) {
            Write-Host "[OK]   $t : disponivel ($($cmd.Source))"
        } else {
            Write-Host "[INFO] $t : nao instalado globalmente (sera resolvido via workspace/devDependencies ou ficara Pendente)"
        }
    }
    Write-Host ""
    return 0
}

function Run-UnitAndComponentChecks {
    Write-Host "=== QA: Testes Unitarios e de Componente (Jest / Vitest / RTL) ==="
    $targets = @("apps/api", "apps/web")
    $ranAny = $false
    $failed = $false

    foreach ($rel in $targets) {
        $dir = Join-Path $RepoRoot $rel
        $pkgPath = Join-Path $dir "package.json"
        if (-not (Test-Path -LiteralPath $pkgPath)) {
            Write-Host "[N/A]  $rel\package.json ausente (pre-codigo)."
            continue
        }
        $pkg = Get-Content -LiteralPath $pkgPath -Raw | ConvertFrom-Json
        $scripts = if ($pkg.scripts) { $pkg.scripts.PSObject.Properties.Name } else { @() }
        if ($scripts -contains "test:cov") {
            $ranAny = $true
            $c = Invoke-QaCmd -Label "$rel -> npm run test:cov" -Exe $npmExe -CmdArgs @("run", "test:cov") -WorkDir $dir
            if ($c -ne 0) { $failed = $true }
        } elseif ($scripts -contains "test") {
            $ranAny = $true
            $c = Invoke-QaCmd -Label "$rel -> npm run test" -Exe $npmExe -CmdArgs @("run", "test") -WorkDir $dir
            if ($c -ne 0) { $failed = $true }
        } else {
            Write-Host "[PEND] Script de teste ausente em $rel\package.json."
        }
    }
    if (-not $ranAny) {
        Write-Host "[N/A]  Nenhuma suite unit/componente disponivel ainda."
    }
    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

function Run-ApiChecks {
    Write-Host "=== QA: Testes de Contrato / API (Newman) ==="
    $apiDir = Join-Path $RepoRoot "tests/api"
    $collections = if (Test-Path -LiteralPath $apiDir) {
        Get-ChildItem -Path $apiDir -Filter "*.postman_collection.json" -ErrorAction SilentlyContinue
    } else { @() }

    if ($collections.Count -eq 0) {
        Write-Host "[N/A]  Nenhuma colecao Newman encontrada em tests/api/."
        Write-Host ""
        return 0
    }
    if (-not (Get-Command newman -ErrorAction SilentlyContinue)) {
        Write-Host "[PEND] Colecoes encontradas ($($collections.Count)), mas CLI 'newman' nao instalada no PATH."
        Write-Host ""
        return 0
    }

    $failed = $false
    foreach ($col in $collections) {
        $c = Invoke-QaCmd -Label "newman run $($col.Name)" -Exe "newman" -CmdArgs @("run", $col.FullName) -WorkDir $RepoRoot
        if ($c -ne 0) { $failed = $true }
    }
    if ($failed) { return 1 } else { return 0 }
}

function Run-E2eChecks {
    Write-Host "=== QA: Testes E2E (Playwright) ==="
    $pwConfig = Get-ChildItem -Path $RepoRoot -Depth 2 -Filter "playwright.config.*" -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $pwConfig) {
        Write-Host "[N/A]  Nenhum playwright.config.* encontrado no workspace."
        Write-Host ""
        return 0
    }
    $pwBin = if ($isWin) { "playwright.cmd" } else { "playwright" }
    $localPw = Join-Path $RepoRoot "node_modules/.bin/$pwBin"
    if (Test-Path -LiteralPath $localPw) {
        $c = Invoke-QaCmd -Label "playwright test" -Exe $localPw -CmdArgs @("test") -WorkDir $pwConfig.DirectoryName
        return $c
    }
    if (Get-Command playwright -ErrorAction SilentlyContinue) {
        $c = Invoke-QaCmd -Label "playwright test" -Exe "playwright" -CmdArgs @("test") -WorkDir $pwConfig.DirectoryName
        return $c
    }
    Write-Host "[PEND] Configuracao Playwright encontrada ($($pwConfig.Name)), mas binario nao instalado."
    Write-Host ""
    return 0
}

$code = 0
switch ($Action) {
    "env"  { $code = Run-EnvCheck }
    "unit" { $code = Run-UnitAndComponentChecks }
    "api"  { $code = Run-ApiChecks }
    "e2e"  { $code = Run-E2eChecks }
    "all"  {
        $cEnv  = Run-EnvCheck
        $cUnit = Run-UnitAndComponentChecks
        $cApi  = Run-ApiChecks
        $cE2e  = Run-E2eChecks
        if (($cEnv -ne 0) -or ($cUnit -ne 0) -or ($cApi -ne 0) -or ($cE2e -ne 0)) {
            Write-Host "Resultado final QA: FALHOU"
            $code = 1
        } else {
            Write-Host "Resultado final QA: VALIDADO (verificar itens [PEND]/[N/A] acima)"
            $code = 0
        }
    }
}
exit $code
