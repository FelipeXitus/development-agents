[CmdletBinding()]
param(
    [ValidateSet("env", "diff", "lint", "sonar", "all")]
    [string]$Action = "all",

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Invoke-RevCmd {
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

function Run-EnvCheck {
    Write-Host "=== Review: Ambiente e Ferramentas (env) ==="
    foreach ($t in @("git", "node", $npmExe, "eslint", "sonar-scanner")) {
        $cmd = Get-Command $t -ErrorAction SilentlyContinue
        if ($cmd) {
            Write-Host "[OK]   $t : disponivel ($($cmd.Source))"
        } else {
            Write-Host "[INFO] $t : nao instalado globalmente (sera resolvido via workspace/CI ou ficara Pendente)"
        }
    }
    Write-Host ""
    return 0
}

function Run-DiffCheck {
    Write-Host "=== Review: Escopo de Alteracoes (git status) ==="
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Host "[PEND] git nao encontrado no PATH."
        Write-Host ""
        return 0
    }
    $c = Invoke-RevCmd -Label "git status -s" -Exe "git" -CmdArgs @("-C", $RepoRoot, "status", "-s") -WorkDir $RepoRoot
    return $c
}

function Run-LintCheck {
    Write-Host "=== Review: Analise Estatica (ESLint - somente leitura) ==="
    $targets = @(".", "apps/api", "apps/web")
    $ranAny = $false
    $failed = $false

    foreach ($rel in $targets) {
        $dir = if ($rel -eq ".") { $RepoRoot } else { Join-Path $RepoRoot $rel }
        $pkgPath = Join-Path $dir "package.json"
        if (-not (Test-Path -LiteralPath $pkgPath)) { continue }
        $pkg = Get-Content -LiteralPath $pkgPath -Raw | ConvertFrom-Json
        $scripts = if ($pkg.scripts) { $pkg.scripts.PSObject.Properties.Name } else { @() }
        if ($scripts -contains "lint") {
            $ranAny = $true
            $c = Invoke-RevCmd -Label "$rel -> npm run lint" -Exe $npmExe -CmdArgs @("run", "lint") -WorkDir $dir
            if ($c -ne 0) { $failed = $true }
        }
    }
    if (-not $ranAny) {
        Write-Host "[N/A]  Nenhum package.json com script 'lint' encontrado (pre-codigo)."
    }
    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

function Run-SonarCheck {
    Write-Host "=== Review: SonarQube Community Build (sonar) ==="
    $sonarProp = Join-Path $RepoRoot "sonar-project.properties"
    if (-not (Test-Path -LiteralPath $sonarProp)) {
        Write-Host "[N/A]  sonar-project.properties ausente (aguardando codigo e configuracao da instancia SonarQube)."
        Write-Host ""
        return 0
    }
    if (-not (Get-Command sonar-scanner -ErrorAction SilentlyContinue)) {
        Write-Host "[PEND] sonar-project.properties presente, mas CLI 'sonar-scanner' nao encontrada no PATH."
        Write-Host ""
        return 0
    }
    if ([string]::IsNullOrWhiteSpace($env:SONAR_TOKEN)) {
        Write-Host "[PEND] Variavel SONAR_TOKEN nao definida; execucao do SonarQube pendente."
        Write-Host ""
        return 0
    }
    $c = Invoke-RevCmd -Label "sonar-scanner" -Exe "sonar-scanner" -CmdArgs @() -WorkDir $RepoRoot
    return $c
}

$code = 0
switch ($Action) {
    "env"   { $code = Run-EnvCheck }
    "diff"  { $code = Run-DiffCheck }
    "lint"  { $code = Run-LintCheck }
    "sonar" { $code = Run-SonarCheck }
    "all"   {
        $cEnv   = Run-EnvCheck
        $cDiff  = Run-DiffCheck
        $cLint  = Run-LintCheck
        $cSonar = Run-SonarCheck
        if (($cEnv -ne 0) -or ($cDiff -ne 0) -or ($cLint -ne 0) -or ($cSonar -ne 0)) {
            Write-Host "Resultado final Review: FALHOU"
            $code = 1
        } else {
            Write-Host "Resultado final Review: VALIDADO (verificar itens [PEND]/[N/A] acima)"
            $code = 0
        }
    }
}
exit $code
