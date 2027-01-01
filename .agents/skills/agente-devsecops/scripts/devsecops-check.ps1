[CmdletBinding()]
param(
    [ValidateSet("env", "secrets", "deps", "docker", "terraform", "all")]
    [string]$Action = "all",

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Invoke-NativeQuiet {
    param(
        [string]$Exe,
        [string[]]$CmdArgs
    )
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $output = & $Exe @CmdArgs 2>&1 | Out-String
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    return @{ Code = [int]$code; Output = $output.Trim() }
}

$isWin = ($PSVersionTable.PSEdition -eq "Desktop") -or ($IsWindows -eq $true)
$npmExe = if ($isWin) { "npm.cmd" } else { "npm" }

function Run-EnvCheck {
    Write-Host "=== DevSecOps: Ambiente e Ferramentas (env) ==="
    $checks = @(
        @{ Name = "git"; Exe = "git"; Args = @("--version") },
        @{ Name = "node"; Exe = "node"; Args = @("-v") },
        @{ Name = "npm"; Exe = $npmExe; Args = @("-v") },
        @{ Name = "docker"; Exe = "docker"; Args = @("--version") },
        @{ Name = "terraform"; Exe = "terraform"; Args = @("version") }
    )

    foreach ($c in $checks) {
        if (Get-Command $c.Exe -ErrorAction SilentlyContinue) {
            $res = Invoke-NativeQuiet -Exe $c.Exe -CmdArgs $c.Args
            $firstLine = ($res.Output -split "`r?`n" | Where-Object { $_ -and $_ -notmatch 'WARNING:' } | Select-Object -First 1)
            if ($res.Code -eq 0 -and $firstLine) {
                Write-Host "[OK]   $($c.Name): $firstLine"
            } else {
                Write-Host "[WARN] $($c.Name): instalado, mas retornou exit code $($res.Code)"
            }
        } else {
            Write-Host "[MISS] $($c.Name): nao encontrado no PATH (Validacao correspondente ficara Pendente)"
        }
    }
    Write-Host ""
    return 0
}

function Run-SecretsCheck {
    Write-Host "=== DevSecOps: Protecao de Credenciais (secrets) ==="
    $failed = $false

    # 1. Verifica se algum arquivo .env real (exceto .env.example) esta rastreado no Git
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $tracked = Invoke-NativeQuiet -Exe "git" -CmdArgs @("-C", $RepoRoot, "ls-files")
        if ($tracked.Code -eq 0) {
            $envFiles = ($tracked.Output -split "`r?`n") | Where-Object {
                ($_ -match '(^|/)\.env(\..+)?$') -and ($_ -notmatch '\.env\.example$')
            }
            if ($envFiles) {
                Write-Host "[FAIL] Arquivos .env rastreados no Git:"
                $envFiles | ForEach-Object { Write-Host "  - $_" }
                $failed = $true
            } else {
                Write-Host "[OK]   Nenhum arquivo .env sensivel rastreado no Git."
            }
        }
    }

    # 2. Varredura basica de padroes de chaves/tokens hardcoded em arquivos versionados/workspace
    $patterns = @(
        @{ Name = "Private Key Block"; Regex = '-----BEGIN (RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----' },
        @{ Name = "AWS Access Key"; Regex = 'AKIA[0-9A-Z]{16}' },
        @{ Name = "GitHub Token"; Regex = 'gh[pousr]_[A-Za-z0-9_]{36,}' },
        @{ Name = "Generic Hardcoded Secret"; Regex = '(?i)(api_key|secret_key|password|passwd|private_key)\s*[:=]\s*["''][^"'']{8,}["'']' }
    )

    $scanFiles = Get-ChildItem -Path $RepoRoot -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object {
        $_.FullName -notmatch '[\\/]\.git[\\/]' -and
        $_.FullName -notmatch '[\\/]node_modules[\\/]' -and
        $_.FullName -notmatch '[\\/]\.venv[\\/]' -and
        $_.FullName -notmatch '[\\/]dist[\\/]' -and
        $_.Name -ne "devsecops-check.ps1" -and
        $_.Extension -in @(".md", ".yml", ".yaml", ".json", ".ts", ".tsx", ".js", ".jsx", ".ps1", ".sh", ".tf", ".tfvars", ".dsl", ".env", ".example")
    }

    $findings = @()
    foreach ($file in $scanFiles) {
        $lines = Get-Content -LiteralPath $file.FullName -ErrorAction SilentlyContinue
        for ($i = 0; $i -lt $lines.Count; $i++) {
            $line = $lines[$i]
            if ($line -match 'CHANGE_ME|REPLACE_ME|example|placeholder|\$\{') { continue }
            foreach ($p in $patterns) {
                if ($line -match $p.Regex) {
                    $rel = [regex]::Replace($file.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
                    $findings += "$($p.Name) em ${rel}:$($i + 1)"
                }
            }
        }
    }

    if ($findings.Count -eq 0) {
        Write-Host "[OK]   Varredura estatica de segredos concluida ($($scanFiles.Count) arquivos verificados, 0 achados)."
    } else {
        Write-Host "[FAIL] Possiveis credenciais detectadas ($($findings.Count)):"
        $findings | ForEach-Object { Write-Host "  - $_" }
        $failed = $true
    }
    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

function Run-DepsCheck {
    Write-Host "=== DevSecOps: Analise de Dependencias (deps / npm audit) ==="
    $pkg = Join-Path $RepoRoot "package.json"
    $lock = Join-Path $RepoRoot "package-lock.json"
    if (-not (Test-Path -LiteralPath $pkg)) {
        Write-Host "[N/A]  package.json nao encontrado (pre-monorepo / Onda 2 ainda nao iniciada)."
        Write-Host ""
        return 0
    }
    if (-not (Test-Path -LiteralPath $lock)) {
        Write-Host "[WARN] package.json existe, mas package-lock.json ausente; npm audit pendente."
        Write-Host ""
        return 0
    }
    if (-not (Get-Command $npmExe -ErrorAction SilentlyContinue)) {
        Write-Host "[MISS] $npmExe nao encontrado; npm audit Pendente."
        Write-Host ""
        return 0
    }

    $res = Invoke-NativeQuiet -Exe $npmExe -CmdArgs @("audit", "--audit-level=high", "--prefix", $RepoRoot)
    if ($res.Code -eq 0) {
        Write-Host "[OK]   npm audit (--audit-level=high) aprovado."
    } else {
        Write-Host "[FAIL] npm audit encontrou vulnerabilidades (exit code $($res.Code)):"
        Write-Host $res.Output
    }
    Write-Host ""
    return $res.Code
}

function Run-DockerCheck {
    Write-Host "=== DevSecOps: Conteineres e Compose (docker) ==="
    $dockerfiles = Get-ChildItem -Path $RepoRoot -Recurse -File -Filter "Dockerfile*" -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]|[\\/]node_modules[\\/]' }
    $composes = Get-ChildItem -Path $RepoRoot -Recurse -File -Filter "docker-compose*.yml" -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]|[\\/]node_modules[\\/]' }

    Write-Host "[INFO] Dockerfiles encontrados: $($dockerfiles.Count)"
    $dockerfiles | ForEach-Object { Write-Host "  - $([regex]::Replace($_.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/'))" }
    Write-Host "[INFO] Arquivos Docker Compose encontrados: $($composes.Count)"
    $composes | ForEach-Object { Write-Host "  - $([regex]::Replace($_.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/'))" }

    if ($composes.Count -gt 0 -and (Get-Command docker -ErrorAction SilentlyContinue)) {
        foreach ($cf in $composes) {
            # Verifica se o subcomando 'docker compose' esta disponivel neste contexto
            $probe = Invoke-NativeQuiet -Exe "docker" -CmdArgs @("compose", "version")
            if ($probe.Code -eq 0) {
                $env:POSTGRES_PASSWORD = if ($env:POSTGRES_PASSWORD) { $env:POSTGRES_PASSWORD } else { "validation_placeholder_only" }
                $env:PGADMIN_DEFAULT_EMAIL = if ($env:PGADMIN_DEFAULT_EMAIL) { $env:PGADMIN_DEFAULT_EMAIL } else { "admin@local.dev" }
                $env:PGADMIN_DEFAULT_PASSWORD = if ($env:PGADMIN_DEFAULT_PASSWORD) { $env:PGADMIN_DEFAULT_PASSWORD } else { "validation_placeholder_only" }
                $cfg = Invoke-NativeQuiet -Exe "docker" -CmdArgs @("compose", "--profile", "tools", "-f", $cf.FullName, "config", "--quiet")
                if ($cfg.Code -eq 0) {
                    Write-Host "[OK]   Compose valido: $($cf.Name)"
                } else {
                    Write-Host "[FAIL] Erro de sintaxe no Compose $($cf.Name): $($cfg.Output)"
                    Write-Host ""
                    return 1
                }
            } else {
                Write-Host "[PEND] 'docker compose' indisponivel neste contexto de execucao; validacao sintatica do Compose pendente."
            }
        }
    }
    Write-Host ""
    return 0
}

function Run-TerraformCheck {
    Write-Host "=== DevSecOps: Infraestrutura como Codigo (terraform) ==="
    $tfDir = Join-Path $RepoRoot "infra/terraform"
    $tfFiles = if (Test-Path -LiteralPath $tfDir) {
        Get-ChildItem -Path $tfDir -Recurse -Filter "*.tf" -ErrorAction SilentlyContinue
    } else { @() }

    if ($tfFiles.Count -eq 0) {
        Write-Host "[N/A]  Nenhum arquivo .tf encontrado em infra/terraform/ (aguardando definicao de provedor Cloud)."
        Write-Host ""
        return 0
    }
    if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
        Write-Host "[PEND] Arquivos .tf presentes ($($tfFiles.Count)), mas CLI 'terraform' nao encontrada no PATH."
        Write-Host ""
        return 0
    }

    $fmt = Invoke-NativeQuiet -Exe "terraform" -CmdArgs @("fmt", "-check", "-recursive", $tfDir)
    if ($fmt.Code -ne 0) {
        Write-Host "[FAIL] terraform fmt -check falhou:"
        Write-Host $fmt.Output
        Write-Host ""
        return 1
    }
    Write-Host "[OK]   terraform fmt -check aprovado."
    Write-Host ""
    return 0
}

$exitCode = 0
switch ($Action) {
    "env"       { $exitCode = Run-EnvCheck }
    "secrets"   { $exitCode = Run-SecretsCheck }
    "deps"      { $exitCode = Run-DepsCheck }
    "docker"    { $exitCode = Run-DockerCheck }
    "terraform" { $exitCode = Run-TerraformCheck }
    "all" {
        $cEnv = Run-EnvCheck
        $cSec = Run-SecretsCheck
        $cDep = Run-DepsCheck
        $cDoc = Run-DockerCheck
        $cTf  = Run-TerraformCheck
        if (($cEnv -ne 0) -or ($cSec -ne 0) -or ($cDep -ne 0) -or ($cDoc -ne 0) -or ($cTf -ne 0)) {
            Write-Host "Resultado final DevSecOps: FALHOU"
            $exitCode = 1
        } else {
            Write-Host "Resultado final DevSecOps: VALIDADO (verificar itens [PEND]/[N/A] acima)"
            $exitCode = 0
        }
    }
}
exit $exitCode
