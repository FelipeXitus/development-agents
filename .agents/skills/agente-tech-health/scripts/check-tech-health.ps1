[CmdletBinding()]
param(
    [ValidateSet("env", "inventory", "audit", "eol", "all")]
    [string]$Action = "all",

    [switch]$WriteInventory,
    [string]$InventoryPath = "docs/tech-health/dependencies-inventory.json",
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Invoke-QuietTool {
    param(
        [string]$Exe,
        [string[]]$CmdArgs
    )
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $out = & $Exe @CmdArgs 2>&1 | Out-String
    $code = [int]$LASTEXITCODE
    $ErrorActionPreference = $prev
    return @{ Code = $code; Output = $out.Trim() }
}

$isWin = ($PSVersionTable.PSEdition -eq "Desktop") -or ($IsWindows -eq $true)
$npmExe = if ($isWin) { "npm.cmd" } else { "npm" }

function Run-EnvCheck {
    Write-Host "=== Tech-Health: Ambiente e Scanners (env) ==="
    $tools = @("node", $npmExe, "gh", "osv-scanner", "trivy")
    foreach ($t in $tools) {
        $cmd = Get-Command $t -ErrorAction SilentlyContinue
        if ($cmd) {
            Write-Host "[OK]   $t : disponivel ($($cmd.Source))"
        } else {
            Write-Host "[PEND] $t : nao instalado localmente (varredura correspondente ficara Pendente ate instalacao ou CI)"
        }
    }
    $depBot = Test-Path -LiteralPath (Join-Path $RepoRoot ".github/dependabot.yml")
    $renovate = Test-Path -LiteralPath (Join-Path $RepoRoot "renovate.json")
    Write-Host "[INFO] Automacao de PRs de dependencias: dependabot.yml=$depBot | renovate.json=$renovate"
    Write-Host ""
    return 0
}

function Run-InventoryCheck {
    Write-Host "=== Tech-Health: Inventario de Dependencias e Runtimes (inventory) ==="
    $components = @()

    # 1. Runtimes locais detectados
    if (Get-Command node -ErrorAction SilentlyContinue) {
        $nv = (Invoke-QuietTool "node" @("-v")).Output
        $components += [PSCustomObject][ordered]@{ name = "node"; version = $nv; ecosystem = "runtime"; source = "local-environment" }
    }
    if (Get-Command python -ErrorAction SilentlyContinue) {
        $pv = (Invoke-QuietTool "python" @("--version")).Output
        $components += [PSCustomObject][ordered]@{ name = "python"; version = $pv; ecosystem = "runtime"; source = "local-environment" }
    }

    # 2. Imagens Docker em infra/docker/docker-compose*.yml
    $composes = Get-ChildItem -Path (Join-Path $RepoRoot "infra") -Recurse -Filter "docker-compose*.yml" -ErrorAction SilentlyContinue
    foreach ($cf in $composes) {
        $rel = [regex]::Replace($cf.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
        $hits = Select-String -Path $cf.FullName -Pattern '^\s*image:\s*(\S+)' -ErrorAction SilentlyContinue
        foreach ($h in $hits) {
            $img = $h.Matches[0].Groups[1].Value.Trim()
            $parts = $img -split ':', 2
            $components += [PSCustomObject][ordered]@{
                name      = $parts[0]
                version   = if ($parts.Count -gt 1) { $parts[1] } else { "unpinned" }
                ecosystem = "docker-image"
                source    = $rel
            }
        }
    }

    # 3. Dependencias Python de documentacao (requirements-docs.txt)
    $reqDocs = Join-Path $RepoRoot "requirements-docs.txt"
    if (Test-Path -LiteralPath $reqDocs) {
        foreach ($l in (Get-Content -LiteralPath $reqDocs)) {
            $trim = $l.Trim()
            if ([string]::IsNullOrWhiteSpace($trim) -or $trim.StartsWith("#")) { continue }
            if ($trim -match '^([A-Za-z0-9_.-]+)\s*(.*)$') {
                $components += [PSCustomObject][ordered]@{
                    name      = $Matches[1]
                    version   = if ($Matches[2]) { $Matches[2].Trim() } else { "unpinned" }
                    ecosystem = "pypi"
                    source    = "requirements-docs.txt"
                }
            }
        }
    }

    # 4. GitHub Actions usadas em .github/workflows/*.yml
    $wfDir = Join-Path $RepoRoot ".github/workflows"
    if (Test-Path -LiteralPath $wfDir) {
        $seenActions = @{}
        foreach ($wf in (Get-ChildItem -Path $wfDir -Filter "*.yml" -ErrorAction SilentlyContinue)) {
            $rel = [regex]::Replace($wf.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
            $hits = Select-String -Path $wf.FullName -Pattern 'uses:\s*([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)@([^\s#]+)' -ErrorAction SilentlyContinue
            foreach ($h in $hits) {
                $actName = $h.Matches[0].Groups[1].Value
                $actVer = $h.Matches[0].Groups[2].Value
                $key = "$actName@$actVer"
                if (-not $seenActions.ContainsKey($key)) {
                    $seenActions[$key] = $true
                    $components += [PSCustomObject][ordered]@{
                        name      = $actName
                        version   = $actVer
                        ecosystem = "github-actions"
                        source    = $rel
                    }
                }
            }
        }
    }

    # 5. Pacotes npm (quando package.json existir no monorepo)
    $pkgFiles = Get-ChildItem -Path $RepoRoot -Depth 2 -Filter "package.json" -ErrorAction SilentlyContinue | Where-Object {
        $_.FullName -notmatch '[\\/]node_modules[\\/]'
    }
    foreach ($pf in $pkgFiles) {
        $rel = [regex]::Replace($pf.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
        $pkg = Get-Content -LiteralPath $pf.FullName -Raw | ConvertFrom-Json
        foreach ($sec in @("dependencies", "devDependencies")) {
            if ($pkg.PSObject.Properties.Name -contains $sec -and $null -ne $pkg.$sec) {
                foreach ($prop in $pkg.$sec.PSObject.Properties) {
                    $components += [PSCustomObject][ordered]@{
                        name      = $prop.Name
                        version   = [string]$prop.Value
                        ecosystem = "npm ($sec)"
                        source    = $rel
                    }
                }
            }
        }
    }

    Write-Host "[OK]   Componentes inventariados: $($components.Count)"
    if ($WriteInventory) {
        $invObj = [ordered]@{
            schemaVersion   = "1.0"
            generatedAtUtc  = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
            generator       = "agente-tech-health/scripts/check-tech-health.ps1"
            componentCount  = $components.Count
            components      = $components
        }
        $destFull = Join-Path $RepoRoot $InventoryPath
        New-Item -ItemType Directory -Path (Split-Path -Parent $destFull) -Force | Out-Null
        $invObj | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $destFull -Encoding UTF8
        Write-Host "[OK]   Inventario salvo em: $InventoryPath"
    }
    Write-Host ""
    return 0
}

function Run-AuditCheck {
    Write-Host "=== Tech-Health: Varredura de Vulnerabilidades (audit) ==="
    $failed = $false

    # npm audit
    $lock = Join-Path $RepoRoot "package-lock.json"
    if (Test-Path -LiteralPath $lock) {
        if (Get-Command $npmExe -ErrorAction SilentlyContinue) {
            $res = Invoke-QuietTool $npmExe @("audit", "--audit-level=high", "--prefix", $RepoRoot)
            if ($res.Code -eq 0) {
                Write-Host "[OK]   npm audit (--audit-level=high) aprovado."
            } else {
                Write-Host "[FAIL] npm audit encontrou vulnerabilidades altas/criticas (exit code $($res.Code))."
                $failed = $true
            }
        } else {
            Write-Host "[PEND] npm.cmd ausente; npm audit pendente."
        }
    } else {
        Write-Host "[N/A]  package-lock.json ausente (pre-monorepo npm)."
    }

    # OSV-Scanner
    if (Get-Command osv-scanner -ErrorAction SilentlyContinue) {
        $res = Invoke-QuietTool "osv-scanner" @("scan", "--recursive", $RepoRoot)
        if ($res.Code -eq 0) { Write-Host "[OK]   osv-scanner aprovado." }
        else { Write-Host "[FAIL] osv-scanner detectou vulnerabilidades (exit code $($res.Code))."; $failed = $true }
    } else {
        Write-Host "[PEND] osv-scanner nao instalado localmente."
    }

    # Trivy
    if (Get-Command trivy -ErrorAction SilentlyContinue) {
        $res = Invoke-QuietTool "trivy" @("fs", "--severity", "HIGH,CRITICAL", "--exit-code", "1", $RepoRoot)
        if ($res.Code -eq 0) { Write-Host "[OK]   trivy fs (HIGH,CRITICAL) aprovado." }
        else { Write-Host "[FAIL] trivy fs encontrou vulnerabilidades (exit code $($res.Code))."; $failed = $true }
    } else {
        Write-Host "[PEND] trivy nao instalado localmente."
    }

    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

function Run-EolCheck {
    Write-Host "=== Tech-Health: Calendario EOL (eol) ==="
    $eolPath = Join-Path $RepoRoot "docs/tech-health/eol-calendar.md"
    if (Test-Path -LiteralPath $eolPath) {
        Write-Host "[OK]   Calendario EOL presente: docs/tech-health/eol-calendar.md"
        Write-Host ""
        return 0
    } else {
        Write-Host "[FAIL] Calendario EOL ausente: docs/tech-health/eol-calendar.md"
        Write-Host ""
        return 1
    }
}

$code = 0
switch ($Action) {
    "env"       { $code = Run-EnvCheck }
    "inventory" { $code = Run-InventoryCheck }
    "audit"     { $code = Run-AuditCheck }
    "eol"       { $code = Run-EolCheck }
    "all"       {
        $cEnv = Run-EnvCheck
        $cInv = Run-InventoryCheck
        $cAud = Run-AuditCheck
        $cEol = Run-EolCheck
        if (($cEnv -ne 0) -or ($cInv -ne 0) -or ($cAud -ne 0) -or ($cEol -ne 0)) {
            Write-Host "Resultado final Tech-Health: FALHOU"
            $code = 1
        } else {
            Write-Host "Resultado final Tech-Health: VALIDADO (verificar itens [PEND]/[N/A] acima)"
            $code = 0
        }
    }
}
exit $code
