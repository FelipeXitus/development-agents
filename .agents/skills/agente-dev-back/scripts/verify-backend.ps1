[CmdletBinding()]
param(
    [string]$AppDir = "apps\api",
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

# 1. Ambiente Node / npm
if (-not (Get-Command node -ErrorAction SilentlyContinue) -or -not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) {
    Write-Error "Node.js ou npm.cmd nao encontrado no PATH."
    exit 2
}
$nodeVer = (& node -v)
$npmVer = (& npm.cmd -v)
Write-Host "[OK]   Ambiente: Node $nodeVer | npm $npmVer"

$fullAppDir = Join-Path $RepoRoot $AppDir
$pkgPath = Join-Path $fullAppDir "package.json"

if (-not (Test-Path -LiteralPath $pkgPath)) {
    Write-Host "[N/A]  Workspace backend nao inicializado ($AppDir\package.json ausente — pre-codigo)."
    Write-Host "Resultado final Backend: NAO APLICAVEL (ambiente validado; aguardando scaffolding do projeto)"
    exit 0
}

$pkg = Get-Content -LiteralPath $pkgPath -Raw | ConvertFrom-Json
$scripts = if ($pkg.scripts) { $pkg.scripts.PSObject.Properties.Name } else { @() }
$failed = $false

# 2. Prisma validate (se schema.prisma existir)
$prismaSchema = Join-Path $fullAppDir "prisma\schema.prisma"
if (Test-Path -LiteralPath $prismaSchema) {
    $c = Invoke-Step -Label "prisma validate" -Exe "npx.cmd" -CmdArgs @("prisma", "validate") -WorkDir $fullAppDir
    if ($c -ne 0) { $failed = $true }
} else {
    Write-Host "[INFO] prisma/schema.prisma nao encontrado; validacao Prisma ignorada."
}

# 3. Scripts padrao de qualidade
foreach ($step in @("lint", "typecheck", "test", "build")) {
    if ($scripts -contains $step) {
        $c = Invoke-Step -Label "npm run $step" -Exe "npm.cmd" -CmdArgs @("run", $step) -WorkDir $fullAppDir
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
