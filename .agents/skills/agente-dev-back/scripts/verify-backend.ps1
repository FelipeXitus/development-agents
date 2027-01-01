[CmdletBinding()]
param(
    [string]$AppDir = "apps/api",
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

Write-Host "=== Verificacao Backend (agente-dev-back) ==="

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
    Write-Host "[N/A]  Workspace backend nao inicializado ($AppDir\package.json ausente — pre-codigo)."
    Write-Host "[INFO] Validacao de schema.prisma e migrations pertence exclusivamente ao agente-database (verify-database.ps1)."
    Write-Host "Resultado final Backend: NAO APLICAVEL (ambiente validado; aguardando scaffolding do projeto)"
    exit 0
}

$pkg = Get-Content -LiteralPath $pkgPath -Raw | ConvertFrom-Json
$scripts = if ($pkg.scripts) { $pkg.scripts.PSObject.Properties.Name } else { @() }
$failed = $false

# 2. Scripts padrao de qualidade backend (sem duplicar validacao DDL do agente-database)
foreach ($step in @("lint", "typecheck", "test", "build")) {
    if ($scripts -contains $step) {
        $c = Invoke-Step -Label "npm run $step" -Exe $npmExe -CmdArgs @("run", $step) -WorkDir $fullAppDir
        if ($c -ne 0) { $failed = $true }
    } else {
        Write-Host "[PEND] Script '$step' nao definido em $AppDir\package.json."
    }
}

if ($failed) {
    Write-Host "Resultado final Backend: FALHOU"
    exit 1
} else {
    Write-Host "Resultado final Backend: VALIDADO"
    exit 0
}
