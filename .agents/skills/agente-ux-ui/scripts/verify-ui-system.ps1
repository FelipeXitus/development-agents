[CmdletBinding()]
param(
    [ValidateSet("env", "docs", "ui", "all")]
    [string]$Action = "all",

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Invoke-UiCmd {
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
    Write-Host "=== UX/UI: Ambiente e Ferramentas (env) ==="
    foreach ($t in @("node", $npmExe, $npxExe)) {
        $cmd = Get-Command $t -ErrorAction SilentlyContinue
        if ($cmd) {
            Write-Host "[OK]   $t : disponivel ($($cmd.Source))"
        } else {
            Write-Host "[MISS] $t : nao encontrado no PATH"
            return 1
        }
    }
    Write-Host ""
    return 0
}

function Run-DocsCheck {
    Write-Host "=== UX/UI: Especificacoes, Fluxos e WCAG em docs/design/ (docs) ==="
    $designDir = Join-Path $RepoRoot "docs/design"
    if (-not (Test-Path -LiteralPath $designDir)) {
        Write-Host "[FAIL] Diretorio docs/design/ nao encontrado."
        Write-Host ""
        return 1
    }
    $mdFiles = Get-ChildItem -Path $designDir -Recurse -Filter "*.md" -ErrorAction SilentlyContinue
    Write-Host "[OK]   Documentos encontrados em docs/design/: $($mdFiles.Count)"
    Write-Host ""
    return 0
}

function Run-UiPackageCheck {
    Write-Host "=== UX/UI: Design System e Storybook em packages/ui/ (ui) ==="
    $uiDir = Join-Path $RepoRoot "packages/ui"
    $pkgPath = Join-Path $uiDir "package.json"
    if (-not (Test-Path -LiteralPath $pkgPath)) {
        Write-Host "[N/A]  packages/ui/package.json ausente (pre-codigo)."
        Write-Host ""
        return 0
    }

    $failed = $false

    # 1. Garante pureza dos componentes em packages/ui/src (sem chamadas HTTP diretas nem import de apps/)
    $srcDir = Join-Path $uiDir "src"
    if (Test-Path -LiteralPath $srcDir) {
        $srcFiles = Get-ChildItem -Path $srcDir -Recurse -File -Include "*.ts", "*.tsx" -ErrorAction SilentlyContinue
        $violations = @()
        foreach ($f in $srcFiles) {
            $hits = Select-String -Path $f.FullName -Pattern '\bfetch\s*\(|axios\.|from\s+["''][^"'']*apps/' -ErrorAction SilentlyContinue
            foreach ($h in $hits) {
                $rel = [regex]::Replace($f.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
                $violations += "${rel}:$($h.LineNumber)"
            }
        }
        if ($violations.Count -gt 0) {
            Write-Host "[FAIL] Acoplamento indevido (HTTP/apps) detectado em packages/ui/src/:"
            $violations | ForEach-Object { Write-Host "  - $_" }
            $failed = $true
        } else {
            Write-Host "[OK]   Pureza de componentes em packages/ui/src/ validada ($($srcFiles.Count) arquivos)."
        }
    }

    # 2. Scripts do pacote UI
    $pkg = Get-Content -LiteralPath $pkgPath -Raw | ConvertFrom-Json
    $scripts = if ($pkg.scripts) { $pkg.scripts.PSObject.Properties.Name } else { @() }
    foreach ($step in @("lint", "typecheck", "build", "build-storybook")) {
        if ($scripts -contains $step) {
            $c = Invoke-UiCmd -Label "packages/ui -> npm run $step" -Exe $npmExe -CmdArgs @("run", $step) -WorkDir $uiDir
            if ($c -ne 0) { $failed = $true }
        } else {
            Write-Host "[PEND] Script '$step' nao definido em packages/ui/package.json."
        }
    }

    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

$code = 0
switch ($Action) {
    "env"  { $code = Run-EnvCheck }
    "docs" { $code = Run-DocsCheck }
    "ui"   { $code = Run-UiPackageCheck }
    "all"  {
        $cEnv = Run-EnvCheck
        $cDoc = Run-DocsCheck
        $cUi  = Run-UiPackageCheck
        if (($cEnv -ne 0) -or ($cDoc -ne 0) -or ($cUi -ne 0)) {
            Write-Host "Resultado final UX/UI: FALHOU"
            $code = 1
        } else {
            Write-Host "Resultado final UX/UI: VALIDADO (verificar itens [PEND]/[N/A] acima)"
            $code = 0
        }
    }
}
exit $code
