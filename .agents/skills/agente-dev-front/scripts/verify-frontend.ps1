[CmdletBinding()]
param(
    [string]$AppDir = "apps/web",
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Invoke-Step {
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

Write-Host "=== Verificacao Frontend (agente-dev-front) ==="

$isWin = ($PSVersionTable.PSEdition -eq "Desktop") -or ($IsWindows -eq $true)
$npmExe = if ($isWin) { "npm.cmd" } else { "npm" }

# 1. Ambiente Node / npm
if (-not (Get-Command node -ErrorAction SilentlyContinue) -or -not (Get-Command $npmExe -ErrorAction SilentlyContinue)) {
    Write-Error "Node.js ou $npmExe nao encontrado no PATH."
    exit 2
}
$nodeVer = (& node -v)
$npmVer = (& $npmExe -v)
Write-Host "[OK]   Ambiente: Node $nodeVer | npm $npmVer"

$fullAppDir = Join-Path $RepoRoot $AppDir
$pkgPath = Join-Path $fullAppDir "package.json"

if (-not (Test-Path -LiteralPath $pkgPath)) {
    Write-Host "[N/A]  Workspace frontend nao inicializado ($AppDir\package.json ausente — pre-codigo)."
    Write-Host "Resultado final Frontend: NAO APLICAVEL (ambiente validado; aguardando scaffolding do projeto)"
    exit 0
}

$failed = $false

# 2. Verificacao de seguranca: nenhum segredo exposto em variaveis VITE_*
$srcFiles = Get-ChildItem -Path $fullAppDir -Recurse -File -Include "*.ts", "*.tsx", "*.js", "*.jsx", ".env*" -ErrorAction SilentlyContinue | Where-Object {
    $_.FullName -notmatch '[\\/]node_modules[\\/]|[\\/]dist[\\/]'
}
$badViteVars = @()
foreach ($f in $srcFiles) {
    $hits = Select-String -Path $f.FullName -Pattern 'VITE_[A-Z0-9_]*(SECRET|PASSWORD|PRIVATE_KEY|JWT_SECRET|DB_PASSWORD)' -ErrorAction SilentlyContinue
    foreach ($h in $hits) {
        $rel = [regex]::Replace($f.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
        $badViteVars += "${rel}:$($h.LineNumber)"
    }
}
if ($badViteVars.Count -gt 0) {
    Write-Host "[FAIL] Possivel exposicao de segredo em variavel publica VITE_*:"
    $badViteVars | ForEach-Object { Write-Host "  - $_" }
    $failed = $true
} else {
    Write-Host "[OK]   Verificacao de seguranca VITE_* aprovada ($($srcFiles.Count) arquivos)."
}

# 3. Scripts padrao de qualidade
$pkg = Get-Content -LiteralPath $pkgPath -Raw | ConvertFrom-Json
$scripts = if ($pkg.scripts) { $pkg.scripts.PSObject.Properties.Name } else { @() }

foreach ($step in @("lint", "typecheck", "build")) {
    if ($scripts -contains $step) {
        $c = Invoke-Step -Label "npm run $step" -Exe $npmExe -CmdArgs @("run", $step) -WorkDir $fullAppDir
        if ($c -ne 0) { $failed = $true }
    } else {
        Write-Host "[PEND] Script '$step' nao definido em $AppDir\package.json."
    }
}

if ($failed) {
    Write-Host "Resultado final Frontend: FALHOU"
    exit 1
} else {
    Write-Host "Resultado final Frontend: VALIDADO"
    exit 0
}
