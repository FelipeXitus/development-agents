[CmdletBinding()]
param(
    [ValidateSet("env", "structure", "stories", "all")]
    [string]$Action = "all",

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Run-EnvCheck {
    Write-Host "=== PO: Ambiente e Ferramentas (env) ==="
    $gh = Get-Command gh -ErrorAction SilentlyContinue
    if ($gh) {
        $prev = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        $ghVer = (& gh --version 2>&1 | Select-Object -First 1 | Out-String).Trim()
        $ErrorActionPreference = $prev
        Write-Host "[OK]   gh CLI: $ghVer ($($gh.Source))"
    } else {
        Write-Host "[INFO] gh CLI: nao encontrada no PATH (sincronizacao GitHub Issues/Projects ficara Pendente)"
    }
    Write-Host ""
    return 0
}

function Run-StructureCheck {
    Write-Host "=== PO: Estrutura de requirements/ e Backlog JSON/YAML (structure) ==="
    $reqDir = Join-Path $RepoRoot "requirements"
    if (-not (Test-Path -LiteralPath $reqDir)) {
        Write-Host "[FAIL] Diretorio requirements/ nao encontrado."
        Write-Host ""
        return 1
    }

    $prds = Get-ChildItem -Path $reqDir -Recurse -Filter "PRD-*.md" -ErrorAction SilentlyContinue
    $stories = Get-ChildItem -Path $reqDir -Recurse -Filter "US-*.md" -ErrorAction SilentlyContinue
    $jsonFiles = Get-ChildItem -Path $reqDir -Recurse -Filter "*.json" -ErrorAction SilentlyContinue

    Write-Host "[INFO] PRDs encontrados      : $($prds.Count)"
    Write-Host "[INFO] Historias US-*        : $($stories.Count)"
    Write-Host "[INFO] Arquivos JSON backlog : $($jsonFiles.Count)"

    $failed = $false
    foreach ($jf in $jsonFiles) {
        try {
            $null = Get-Content -LiteralPath $jf.FullName -Raw | ConvertFrom-Json
            Write-Host "[OK]   JSON valido: $($jf.Name)"
        } catch {
            Write-Host "[FAIL] JSON invalido em $($jf.FullName): $($_.Exception.Message)"
            $failed = $true
        }
    }

    if ($prds.Count -eq 0 -and $stories.Count -eq 0) {
        Write-Host "[N/A]  Nenhum PRD ou historia US-* cadastrado ainda em requirements/."
    }
    Write-Host ""
    if ($failed) { return 1 } else { return 0 }
}

function Run-StoriesCheck {
    Write-Host "=== PO: Integridade de Historias e IDs Unicos (stories) ==="
    $reqDir = Join-Path $RepoRoot "requirements"
    $stories = if (Test-Path -LiteralPath $reqDir) {
        Get-ChildItem -Path $reqDir -Recurse -Filter "US-*.md" -ErrorAction SilentlyContinue
    } else { @() }

    if ($stories.Count -eq 0) {
        Write-Host "[N/A]  Nenhuma historia US-*.md para validar em requirements/."
        Write-Host ""
        return 0
    }

    $seenIds = @{}
    $errors = @()

    foreach ($st in $stories) {
        $content = Get-Content -LiteralPath $st.FullName -Raw
        if ($st.BaseName -match '^(US-\d+)') {
            $id = $Matches[1].ToUpperInvariant()
            if ($seenIds.ContainsKey($id)) {
                $errors += "ID duplicado '$id': $($st.Name) e $($seenIds[$id])"
            } else {
                $seenIds[$id] = $st.Name
            }
        }
        if ($content -notmatch '(?i)Crit[eé]rios de Aceite') {
            $errors += "$($st.Name): secao 'Criterios de Aceite' ausente"
        }
        if ($content -notmatch '(?i)Prioridade') {
            $errors += "$($st.Name): campo 'Prioridade' ausente"
        }
        if ($content -notmatch '(?i)Status') {
            $errors += "$($st.Name): campo 'Status' ausente"
        }
    }

    if ($errors.Count -eq 0) {
        Write-Host "[OK]   Todas as historias validadas ($($stories.Count) arquivos, 0 duplicidades ou lacunas estruturais)."
        Write-Host ""
        return 0
    } else {
        Write-Host "[FAIL] Problemas encontrados nas historias ($($errors.Count)):"
        $errors | ForEach-Object { Write-Host "  - $_" }
        Write-Host ""
        return 1
    }
}

$code = 0
switch ($Action) {
    "env"       { $code = Run-EnvCheck }
    "structure" { $code = Run-StructureCheck }
    "stories"   { $code = Run-StoriesCheck }
    "all"       {
        $cEnv = Run-EnvCheck
        $cStr = Run-StructureCheck
        $cSto = Run-StoriesCheck
        if (($cEnv -ne 0) -or ($cStr -ne 0) -or ($cSto -ne 0)) {
            Write-Host "Resultado final PO: FALHOU"
            $code = 1
        } else {
            Write-Host "Resultado final PO: VALIDADO (verificar itens [N/A]/[INFO] acima)"
            $code = 0
        }
    }
}
exit $code
