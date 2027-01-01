[CmdletBinding()]
param(
    [ValidateSet("env", "nav", "links", "mermaid", "build", "all")]
    [string]$Action = "all",

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Get-MkDocsExe {
    foreach ($candidate in @(".venv/Scripts/mkdocs.exe", ".venv/bin/mkdocs")) {
        $p = Join-Path $RepoRoot $candidate
        if (Test-Path -LiteralPath $p) { return $p }
    }
    $cmd = Get-Command mkdocs -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

function Run-EnvCheck {
    Write-Host "=== Doc: Ambiente e Ferramentas (env) ==="
    $isWin = ($PSVersionTable.PSEdition -eq "Desktop") -or ($IsWindows -eq $true)
    $pyOrder = if ($isWin) { @("python", "python3") } else { @("python3", "python") }
    $py = $null
    foreach ($cand in $pyOrder) {
        $c = Get-Command $cand -ErrorAction SilentlyContinue
        if ($c -and $c.Source -notmatch 'WindowsApps') { $py = $c; break }
    }
    if ($py) {
        $prev = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        $pyVer = (& $py.Source --version 2>&1 | Out-String).Trim()
        $ErrorActionPreference = $prev
        Write-Host "[OK]   python: $pyVer ($($py.Source))"
    } else {
        Write-Host "[MISS] python: nao encontrado no PATH"
    }

    $mk = Get-MkDocsExe
    if ($mk) {
        $prev = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        $mkVer = (& $mk --version 2>&1 | Out-String).Trim()
        $ErrorActionPreference = $prev
        Write-Host "[OK]   mkdocs: $mkVer ($mk)"
    } else {
        Write-Host "[PEND] mkdocs: nao instalado (instale com: python -m venv .venv; pip install -r requirements-docs.txt)"
    }

    $mmdc = Get-Command mmdc -ErrorAction SilentlyContinue
    if ($mmdc) {
        Write-Host "[OK]   mmdc: disponivel ($($mmdc.Source))"
    } else {
        Write-Host "[INFO] mmdc (mermaid-cli): nao instalado (renderizacao visual Mermaid via MkDocs/editor)"
    }
    Write-Host ""
    return 0
}

function Run-NavCheck {
    Write-Host "=== Doc: Validacao de Navegacao (mkdocs.yml) ==="
    $mkYml = Join-Path $RepoRoot "mkdocs.yml"
    $docsDir = Join-Path $RepoRoot "docs"
    if (-not (Test-Path -LiteralPath $mkYml)) {
        Write-Host "[FAIL] mkdocs.yml nao encontrado na raiz do repositorio."
        Write-Host ""
        return 1
    }

    $lines = Get-Content -LiteralPath $mkYml
    $inNav = $false
    $entries = @()
    foreach ($line in $lines) {
        if ($line -match '^nav:\s*$') { $inNav = $true; continue }
        if ($inNav -and $line -match '^\S') { $inNav = $false }
        if ($inNav -and $line -match ':\s*([^\s#]+\.md)\s*$') {
            $entries += $Matches[1].Trim()
        }
    }

    if ($entries.Count -eq 0) {
        Write-Host "[FAIL] Nenhuma pagina .md encontrada na secao nav: de mkdocs.yml."
        Write-Host ""
        return 1
    }

    $missing = @()
    foreach ($e in $entries) {
        $full = Join-Path $docsDir $e
        if (-not (Test-Path -LiteralPath $full)) {
            $missing += $e
        }
    }

    if ($missing.Count -eq 0) {
        Write-Host "[OK]   Navegacao mkdocs.yml valida ($($entries.Count) paginas verificadas em docs/)."
        Write-Host ""
        return 0
    } else {
        Write-Host "[FAIL] Paginas ausentes referenciadas em mkdocs.yml ($($missing.Count)):"
        $missing | ForEach-Object { Write-Host "  - docs/$_" }
        Write-Host ""
        return 1
    }
}

function Run-LinksCheck {
    Write-Host "=== Doc: Auditoria de Links MkDocs Strict em docs/ (links) ==="
    $docsRoot = [System.IO.Path]::GetFullPath((Join-Path $RepoRoot "docs"))
    $mdFiles = Get-ChildItem -Path $docsRoot -Recurse -Filter "*.md" -ErrorAction SilentlyContinue
    $issues = @()

    foreach ($f in $mdFiles) {
        $raw = Get-Content -LiteralPath $f.FullName -Raw -ErrorAction SilentlyContinue
        if ([string]::IsNullOrWhiteSpace($raw)) { continue }
        foreach ($m in [regex]::Matches($raw, '\[[^\]]+\]\(([^)#]+)(?:#[^)]+)?\)')) {
            $t = $m.Groups[1].Value.Trim()
            if ($t -match '^(https?:|mailto:|file:)' -or $t -match '<[^>]+>') { continue }
            $targetFull = [System.IO.Path]::GetFullPath((Join-Path $f.DirectoryName $t))
            $exists = Test-Path -LiteralPath $targetFull
            $inDocs = $targetFull.StartsWith($docsRoot, [System.StringComparison]::OrdinalIgnoreCase)
            if (-not $exists -or -not $inDocs) {
                $rel = $f.FullName.Substring($docsRoot.Length + 1).Replace('\', '/')
                $reason = if (-not $exists) { "destino ausente" } else { "link escapa de docs/ (quebra mkdocs --strict)" }
                $issues += "docs/$rel -> ($t) [$reason]"
            }
        }
    }

    if ($issues.Count -eq 0) {
        Write-Host "[OK]   Links MkDocs strict validados ($($mdFiles.Count) arquivos em docs/, 0 problemas)."
        Write-Host ""
        return 0
    } else {
        Write-Host "[FAIL] Links incompativeis com mkdocs --strict ($($issues.Count)):"
        $issues | ForEach-Object { Write-Host "  - $_" }
        Write-Host ""
        return 1
    }
}

function Run-MermaidCheck {
    Write-Host "=== Doc: Auditoria de Blocos Mermaid em docs/ ==="
    $docsDir = Join-Path $RepoRoot "docs"
    $mdFiles = Get-ChildItem -Path $docsDir -Recurse -Filter "*.md" -ErrorAction SilentlyContinue
    $validHeaders = '^(flowchart|graph|sequenceDiagram|stateDiagram|stateDiagram-v2|classDiagram|erDiagram|gantt|pie|gitGraph|journey|mindmap|timeline|xychart-beta)\b'
    $blockCount = 0
    $errors = @()

    foreach ($f in $mdFiles) {
        $lines = Get-Content -LiteralPath $f.FullName -ErrorAction SilentlyContinue
        $inMermaid = $false
        $expectHeader = $false
        $startLine = 0
        for ($i = 0; $i -lt $lines.Count; $i++) {
            $l = $lines[$i].Trim()
            if (-not $inMermaid -and $l -match '^```mermaid\s*$') {
                $inMermaid = $true
                $expectHeader = $true
                $startLine = $i + 1
                $blockCount++
                continue
            }
            if ($inMermaid) {
                if ($l -match '^```\s*$') {
                    if ($expectHeader) {
                        $rel = [regex]::Replace($f.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
                        $errors += "${rel}:$startLine -> bloco Mermaid vazio"
                    }
                    $inMermaid = $false
                    $expectHeader = $false
                    continue
                }
                if ($expectHeader) {
                    if ([string]::IsNullOrWhiteSpace($l) -or $l -match '^%%') { continue }
                    if ($l -notmatch $validHeaders) {
                        $rel = [regex]::Replace($f.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
                        $errors += "${rel}:$($i + 1) -> cabecalho Mermaid nao reconhecido: '$l'"
                    }
                    $expectHeader = $false
                }
            }
        }
        if ($inMermaid) {
            $rel = [regex]::Replace($f.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
            $errors += "${rel}:$startLine -> bloco Mermaid nao fechado"
        }
    }

    if ($errors.Count -eq 0) {
        Write-Host "[OK]   Blocos Mermaid auditados em docs/ ($blockCount blocos em $($mdFiles.Count) arquivos, 0 erros estruturais)."
        Write-Host ""
        return 0
    } else {
        Write-Host "[FAIL] Erros estruturais em blocos Mermaid ($($errors.Count)):"
        $errors | ForEach-Object { Write-Host "  - $_" }
        Write-Host ""
        return 1
    }
}

function Run-BuildCheck {
    Write-Host "=== Doc: Build Estrito MkDocs Material (build) ==="
    $mk = Get-MkDocsExe
    if (-not $mk) {
        Write-Host "[PEND] mkdocs nao instalado localmente; 'mkdocs build --strict' classificado como Pendente."
        Write-Host ""
        return 0
    }
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    Push-Location $RepoRoot
    try {
        & $mk build --strict 2>&1 | ForEach-Object { Write-Host "$_" }
        $code = [int]$LASTEXITCODE
    } finally {
        Pop-Location
        $ErrorActionPreference = $prev
    }
    if ($code -eq 0) {
        Write-Host "[OK]   mkdocs build --strict aprovado."
    } else {
        Write-Host "[FAIL] mkdocs build --strict falhou (exit code $code)."
    }
    Write-Host ""
    return $code
}

$code = 0
switch ($Action) {
    "env"     { $code = Run-EnvCheck }
    "nav"     { $code = Run-NavCheck }
    "links"   { $code = Run-LinksCheck }
    "mermaid" { $code = Run-MermaidCheck }
    "build"   { $code = Run-BuildCheck }
    "all"     {
        $cEnv = Run-EnvCheck
        $cNav = Run-NavCheck
        $cLnk = Run-LinksCheck
        $cMmd = Run-MermaidCheck
        $cBld = Run-BuildCheck
        if (($cEnv -ne 0) -or ($cNav -ne 0) -or ($cLnk -ne 0) -or ($cMmd -ne 0) -or ($cBld -ne 0)) {
            Write-Host "Resultado final Doc: FALHOU"
            $code = 1
        } else {
            Write-Host "Resultado final Doc: VALIDADO (verificar itens [PEND] acima)"
            $code = 0
        }
    }
}
exit $code
