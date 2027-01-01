[CmdletBinding()]
param(
    [ValidateSet("env", "commits", "semver", "docs-sync", "release-ready", "all")]
    [string]$Action = "all",

    [switch]$StrictCommits,
    [int]$CommitLimit = 10,
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Invoke-GovTool {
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

function Run-EnvCheck {
    Write-Host "=== Governance: Ambiente e Ferramentas (env) ==="
    foreach ($t in @("git", "gh", "node", "commitlint", "changeset")) {
        $cmd = Get-Command $t -ErrorAction SilentlyContinue
        if ($cmd) {
            Write-Host "[OK]   $t : disponivel ($($cmd.Source))"
        } else {
            Write-Host "[INFO] $t : nao instalado globalmente (sera resolvido via workspace/devDependencies na fase de monorepo)"
        }
    }
    Write-Host ""
    return 0
}

function Run-CommitsCheck {
    Write-Host "=== Governance: Conventional Commits e Branches (commits) ==="
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Host "[PEND] git nao encontrado no PATH."
        Write-Host ""
        return 0
    }

    $branchRes = Invoke-GovTool "git" @("-C", $RepoRoot, "rev-parse", "--abbrev-ref", "HEAD")
    $branch = $branchRes.Output
    $validBranchPattern = '^(main|master|develop|(feat|fix|docs|refactor|perf|test|build|ci|chore|release)/[a-z0-9._-]+)$'
    if ($branch -match $validBranchPattern) {
        Write-Host "[OK]   Branch atual conforme padrao: $branch"
    } else {
        Write-Host "[WARN] Branch atual fora da convencao recomendada: $branch"
    }

    $logRes = Invoke-GovTool "git" @("-C", $RepoRoot, "log", "-n", "$CommitLimit", "--pretty=format:%h|%s")
    if ($logRes.Code -ne 0 -or [string]::IsNullOrWhiteSpace($logRes.Output)) {
        Write-Host "[N/A]  Nenhum commit no historico Git ainda."
        Write-Host ""
        return 0
    }

    $ccPattern = '^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9._/-]+\))?!?: .+'
    $lines = $logRes.Output -split "`r?`n"
    $compliant = 0
    $nonCompliant = @()
    foreach ($l in $lines) {
        $parts = $l -split '\|', 2
        if ($parts.Count -lt 2) { continue }
        $hash = $parts[0]; $subj = $parts[1]
        if ($subj -match $ccPattern -or $subj -match '^Merge ') {
            $compliant++
        } else {
            $nonCompliant += "$hash -> $subj"
        }
    }

    Write-Host "[INFO] Commits inspecionados: $($lines.Count) | Conformes Conventional Commits: $compliant | Fora do padrao: $($nonCompliant.Count)"
    if ($nonCompliant.Count -gt 0) {
        $nonCompliant | Select-Object -First 5 | ForEach-Object { Write-Host "  - $_" }
        if ($StrictCommits) {
            Write-Host "[FAIL] Modo -StrictCommits ativo: commits fora do padrao detectados."
            Write-Host ""
            return 1
        }
    }
    Write-Host ""
    return 0
}

function Run-SemverCheck {
    Write-Host "=== Governance: SemVer, Changesets e CHANGELOG (semver) ==="
    $failed = $false
    $changelog = Join-Path $RepoRoot "CHANGELOG.md"
    if (Test-Path -LiteralPath $changelog) {
        $raw = Get-Content -LiteralPath $changelog -Raw
        if ($raw -match '## \[Unreleased\]|## \[\d+\.\d+\.\d+\]') {
            Write-Host "[OK]   CHANGELOG.md presente e aderente a Keep a Changelog / SemVer."
        } else {
            Write-Host "[FAIL] CHANGELOG.md presente, mas sem cabecalho SemVer/Unreleased padrao."
            $failed = $true
        }
    } else {
        Write-Host "[FAIL] CHANGELOG.md ausente na raiz do repositorio."
        $failed = $true
    }

    $tagsRes = Invoke-GovTool "git" @("-C", $RepoRoot, "tag", "--list")
    $tags = if ($tagsRes.Code -eq 0 -and -not [string]::IsNullOrWhiteSpace($tagsRes.Output)) {
        ($tagsRes.Output -split "`r?`n")
    } else { @() }
    $badTags = $tags | Where-Object { $_ -notmatch '^v\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$' }
    if ($tags.Count -eq 0) {
        Write-Host "[INFO] Nenhuma tag de release publicada ainda (pre-v1.0.0)."
    } elseif ($badTags.Count -eq 0) {
        Write-Host "[OK]   Tags Git SemVer validas ($($tags.Count))."
    } else {
        Write-Host "[WARN] Tags fora do formato SemVer vX.Y.Z: $($badTags -join ', ')"
    }

    $changesetDir = Join-Path $RepoRoot ".changeset"
    if (Test-Path -LiteralPath $changesetDir) {
        Write-Host "[OK]   Changesets configurado (.changeset/)."
    } else {
        Write-Host "[N/A]  .changeset/ ainda nao inicializado (sera criado junto ao monorepo Turborepo)."
    }
    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

function Run-DocsSyncCheck {
    Write-Host "=== Governance: Conformidade Documental e Guardrails de Aprendizagem (docs-sync) ==="
    $failed = $false
    foreach ($req in @("docs/governance/quality-gates.md", "docs/knowledge/knowledge-index.json", "docs/evals/scorecards/EVAL-baseline.json")) {
        if (Test-Path -LiteralPath (Join-Path $RepoRoot $req)) {
            Write-Host "[OK]   Artefato de auditoria presente: $req"
        } else {
            Write-Host "[FAIL] Artefato de auditoria ausente: $req"
            $failed = $true
        }
    }

    $guardScript = Join-Path $RepoRoot ".agents/skills/agente-knowledge-rag/scripts/validate-learning-proposal.ps1"
    if (Test-Path -LiteralPath $guardScript) {
        $isWin = ($PSVersionTable.PSEdition -eq "Desktop") -or ($IsWindows -eq $true)
        $psExe = if ($PSVersionTable.PSEdition -eq "Core") { "pwsh" } else { "powershell" }
        $gArgs = if ($isWin) { @("-ExecutionPolicy", "Bypass", "-File", $guardScript) } else { @("-File", $guardScript) }
        $res = Invoke-GovTool $psExe $gArgs
        if ($res.Code -eq 0) {
            Write-Host "[OK]   Guardrails de aprendizagem continua validados (0 propostas bloqueadas)."
        } else {
            Write-Host "[FAIL] Proposta(s) de aprendizagem falharam nos 4 Guardrails."
            $failed = $true
        }
    }
    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

function Run-ReleaseReadyCheck {
    Write-Host "=== Governance: Prontidao de Release (release-ready) ==="
    $qgReport = Join-Path $RepoRoot "docs/governance/quality-gates-report.json"
    if (-not (Test-Path -LiteralPath $qgReport)) {
        Write-Host "[PEND] docs/governance/quality-gates-report.json ausente; execute scripts/run-quality-gates.ps1 -WriteReport."
        Write-Host ""
        return 0
    }
    $qg = Get-Content -LiteralPath $qgReport -Raw | ConvertFrom-Json
    if ([int]$qg.blockingFailures -eq 0) {
        Write-Host "[OK]   Quality Gates report aprovados (overallStatus=$($qg.overallStatus), blockingFailures=0)."
    } else {
        Write-Host "[FAIL] Quality Gates com $($qg.blockingFailures) falha(s) bloqueante(s) — Release NO-GO."
        Write-Host ""
        return 1
    }
    Write-Host ""
    return 0
}

$code = 0
switch ($Action) {
    "env"           { $code = Run-EnvCheck }
    "commits"       { $code = Run-CommitsCheck }
    "semver"        { $code = Run-SemverCheck }
    "docs-sync"     { $code = Run-DocsSyncCheck }
    "release-ready" { $code = Run-ReleaseReadyCheck }
    "all" {
        $c1 = Run-EnvCheck
        $c2 = Run-CommitsCheck
        $c3 = Run-SemverCheck
        $c4 = Run-DocsSyncCheck
        $c5 = Run-ReleaseReadyCheck
        if (($c1 -ne 0) -or ($c2 -ne 0) -or ($c3 -ne 0) -or ($c4 -ne 0) -or ($c5 -ne 0)) {
            Write-Host "Resultado final Governance: FALHOU"
            $code = 1
        } else {
            Write-Host "Resultado final Governance: VALIDADO (verificar itens [INFO]/[PEND]/[N/A] acima)"
            $code = 0
        }
    }
}
exit $code
