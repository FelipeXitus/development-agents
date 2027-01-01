[CmdletBinding()]
param(
    [ValidateSet("env", "prisma", "docs", "sql", "all")]
    [string]$Action = "all",

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Invoke-DbCmd {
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
    Write-Host "=== Database: Ambiente e Ferramentas (env) ==="
    foreach ($t in @("node", $npmExe, $npxExe, "docker", "psql")) {
        $cmd = Get-Command $t -ErrorAction SilentlyContinue
        if ($cmd) {
            Write-Host "[OK]   $t : disponivel ($($cmd.Source))"
        } else {
            Write-Host "[INFO] $t : nao encontrado no PATH (pode ser executado via container Docker postgres)"
        }
    }
    $compose = Join-Path $RepoRoot "infra/docker/docker-compose.local.yml"
    if (Test-Path -LiteralPath $compose) {
        $hasPgVector = Select-String -Path $compose -Pattern "pgvector/pgvector" -Quiet
        $hasPgAdmin = Select-String -Path $compose -Pattern "pgadmin" -Quiet
        Write-Host "[OK]   Compose local presente (pgvector=$hasPgVector, pgAdmin=$hasPgAdmin)"
    } else {
        Write-Host "[WARN] infra/docker/docker-compose.local.yml ausente."
    }
    Write-Host ""
    return 0
}

function Run-PrismaCheck {
    Write-Host "=== Database: Schema Prisma e Migrations (prisma) ==="
    $schemaPath = Join-Path $RepoRoot "apps/api/prisma/schema.prisma"
    if (-not (Test-Path -LiteralPath $schemaPath)) {
        Write-Host "[N/A]  apps/api/prisma/schema.prisma ausente (pre-codigo)."
        Write-Host ""
        return 0
    }

    $failed = $false
    $raw = Get-Content -LiteralPath $schemaPath -Raw
    if ($raw -match 'url\s*=\s*"postgres(ql)?://') {
        Write-Host "[FAIL] String de conexao hardcoded detectada em schema.prisma! Use env(`"DATABASE_URL`")."
        $failed = $true
    } else {
        Write-Host "[OK]   Nenhuma string de conexao hardcoded detectada em schema.prisma."
    }

    $apiDir = Join-Path $RepoRoot "apps/api"
    $prismaName = if ($isWin) { "prisma.cmd" } else { "prisma" }
    $localPrisma = Join-Path $RepoRoot "node_modules/.bin/$prismaName"
    $apiPrisma = Join-Path $apiDir "node_modules/.bin/$prismaName"
    $prismaBin = if (Test-Path -LiteralPath $apiPrisma) { $apiPrisma } elseif (Test-Path -LiteralPath $localPrisma) { $localPrisma } else { $null }

    if ($prismaBin) {
        $c1 = Invoke-DbCmd -Label "prisma validate" -Exe $prismaBin -CmdArgs @("validate", "--schema", $schemaPath) -WorkDir $apiDir
        if ($c1 -ne 0) { $failed = $true }
        $c2 = Invoke-DbCmd -Label "prisma format --check" -Exe $prismaBin -CmdArgs @("format", "--check", "--schema", $schemaPath) -WorkDir $apiDir
        if ($c2 -ne 0) { $failed = $true }
    } else {
        Write-Host "[PEND] Binario local do Prisma nao instalado; 'prisma validate' pendente ate npm install."
    }

    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

function Run-DocsCheck {
    Write-Host "=== Database: Documentacao e DERs em docs/database/ (docs) ==="
    $dbDocs = Join-Path $RepoRoot "docs/database"
    if (-not (Test-Path -LiteralPath $dbDocs)) {
        Write-Host "[FAIL] Diretorio docs/database/ nao encontrado."
        Write-Host ""
        return 1
    }
    $mdFiles = Get-ChildItem -Path $dbDocs -Recurse -Filter "*.md" -ErrorAction SilentlyContinue
    Write-Host "[OK]   Documentos encontrados em docs/database/: $($mdFiles.Count)"
    Write-Host ""
    return 0
}

function Run-SqlCheck {
    Write-Host "=== Database: Auditoria de Scripts SQL (sql) ==="
    $sqlFiles = @()
    foreach ($dir in @("apps/api/prisma", "docs/database")) {
        $full = Join-Path $RepoRoot $dir
        if (Test-Path -LiteralPath $full) {
            $sqlFiles += Get-ChildItem -Path $full -Recurse -Filter "*.sql" -ErrorAction SilentlyContinue
        }
    }
    if ($sqlFiles.Count -eq 0) {
        Write-Host "[N/A]  Nenhum arquivo .sql encontrado ainda."
        Write-Host ""
        return 0
    }

    $failed = $false
    foreach ($f in $sqlFiles) {
        $hits = Select-String -Path $f.FullName -Pattern '(?i)\b(DROP\s+DATABASE|ALTER\s+USER\s+\S+\s+WITH\s+PASSWORD)\b' -ErrorAction SilentlyContinue
        if ($hits) {
            Write-Host "[FAIL] Comando SQL perigoso/sensivel detectado em $($f.FullName)"
            $failed = $true
        }
    }
    if (-not $failed) {
        Write-Host "[OK]   Scripts SQL auditados ($($sqlFiles.Count) arquivos, 0 comandos bloqueados)."
    }
    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

$code = 0
switch ($Action) {
    "env"    { $code = Run-EnvCheck }
    "prisma" { $code = Run-PrismaCheck }
    "docs"   { $code = Run-DocsCheck }
    "sql"    { $code = Run-SqlCheck }
    "all"    {
        $cEnv = Run-EnvCheck
        $cPri = Run-PrismaCheck
        $cDoc = Run-DocsCheck
        $cSql = Run-SqlCheck
        if (($cEnv -ne 0) -or ($cPri -ne 0) -or ($cDoc -ne 0) -or ($cSql -ne 0)) {
            Write-Host "Resultado final Database: FALHOU"
            $code = 1
        } else {
            Write-Host "Resultado final Database: VALIDADO (verificar itens [PEND]/[N/A] acima)"
            $code = 0
        }
    }
}
exit $code
