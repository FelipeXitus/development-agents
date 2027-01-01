[CmdletBinding()]
param(
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

Write-Host "=== Validacao de Mensagens e Handoffs (validate-messages) ==="

$schemaPath = Join-Path $RepoRoot ".agents/schemas/agent-message.schema.json"
if (-not (Test-Path -LiteralPath $schemaPath)) {
    Write-Host "[FAIL] Schema ausente: .agents/schemas/agent-message.schema.json"
    exit 1
}

$schema = Get-Content -LiteralPath $schemaPath -Raw | ConvertFrom-Json
$validTypes = @($schema.properties.type.enum)
$validAgents = @($schema.properties.from.enum)
$validPriorities = @($schema.properties.priority.enum)
$validStatuses = @($schema.properties.status.enum)
$validValStatuses = @($schema.properties.validation_status.enum)
$requiredKeys = @($schema.required)

Write-Host "[OK]   Schema carregado (.agents/schemas/agent-message.schema.json; $($validAgents.Count) participantes validos)."

$dirs = @(
    (Join-Path $RepoRoot "docs/orchestration/handoffs"),
    (Join-Path $RepoRoot "docs/architecture/handoff")
)

$msgFiles = @()
foreach ($d in $dirs) {
    if (Test-Path -LiteralPath $d) {
        $msgFiles += Get-ChildItem -Path $d -Filter "*.md" -ErrorAction SilentlyContinue
    }
}

if ($msgFiles.Count -eq 0) {
    Write-Host "[N/A]  Nenhuma mensagem/handoff ativa para validar ainda."
    Write-Host "Resultado final Mensagens: VALIDADO (schema integro; 0 mensagens ativas)"
    exit 0
}

$errors = @()

foreach ($f in $msgFiles) {
    $rel = [regex]::Replace($f.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
    $raw = Get-Content -LiteralPath $f.FullName -Raw
    if ($raw -notmatch '(?s)^---\r?\n(.*?)\r?\n---') {
        $errors += "${rel}: frontmatter YAML obrigatorio ausente"
        continue
    }

    $fmLines = $Matches[1] -split "`r?`n"
    $kv = @{}
    $artifactsOut = @()
    $currentListKey = $null

    foreach ($l in $fmLines) {
        if ($l -match '^\s*#\s*' -or [string]::IsNullOrWhiteSpace($l)) { continue }
        if ($l -match '^\s*-\s+(.+)$' -and $currentListKey) {
            if ($currentListKey -eq "artifacts_out") {
                $artifactsOut += $Matches[1].Trim().Trim('"').Trim("'")
            }
            continue
        }
        $currentListKey = $null
        if ($l -match '^([a-zA-Z0-9_]+):\s*(.*)$') {
            $k = $Matches[1].Trim()
            $v = ($Matches[2].Trim() -replace '\s+#.*$', '').Trim().Trim('"').Trim("'")
            if ([string]::IsNullOrEmpty($v)) {
                $currentListKey = $k
            } else {
                $kv[$k] = $v
            }
        }
    }

    foreach ($rk in $requiredKeys) {
        if (-not $kv.ContainsKey($rk)) {
            $errors += "${rel}: campo obrigatorio '$rk' ausente"
        }
    }

    if ($kv.ContainsKey("type") -and ($validTypes -notcontains $kv["type"])) {
        $errors += "${rel}: type invalido '$($kv["type"])'"
    }
    if ($kv.ContainsKey("from") -and ($validAgents -notcontains $kv["from"])) {
        $errors += "${rel}: agente 'from' invalido '$($kv["from"])'"
    }
    if ($kv.ContainsKey("to") -and ($validAgents -notcontains $kv["to"])) {
        $errors += "${rel}: agente 'to' invalido '$($kv["to"])'"
    }
    if ($kv.ContainsKey("priority") -and ($validPriorities -notcontains $kv["priority"])) {
        $errors += "${rel}: priority invalida '$($kv["priority"])'"
    }
    if ($kv.ContainsKey("status") -and ($validStatuses -notcontains $kv["status"])) {
        $errors += "${rel}: status invalido '$($kv["status"])'"
    }
    if ($kv.ContainsKey("validation_status") -and ($validValStatuses -notcontains $kv["validation_status"])) {
        $errors += "${rel}: validation_status invalido '$($kv["validation_status"])'"
    }
    if ($kv.ContainsKey("rework_cycle")) {
        $rc = 0
        if (-not [int]::TryParse($kv["rework_cycle"], [ref]$rc) -or $rc -lt 0) {
            $errors += "${rel}: rework_cycle deve ser inteiro >= 0"
        } elseif ($rc -ge 2 -and $kv["type"] -ne "ESCALATION") {
            $errors += "${rel}: rework_cycle=$rc exige ESCALATION obrigatoria (regra anti-loop)"
        }
    }
    if ($kv["type"] -eq "HANDOFF" -and $kv["validation_status"] -eq "failed") {
        $errors += "${rel}: HANDOFF nao pode ter validation_status=failed"
    }
    foreach ($ao in $artifactsOut) {
        if ($ao -match '<[^>]+>') { continue }
        $fullOut = Join-Path $RepoRoot $ao
        if (-not (Test-Path -LiteralPath $fullOut)) {
            $errors += "${rel}: artifact_out nao encontrado: $ao"
        }
    }
}

if ($errors.Count -eq 0) {
    Write-Host "[OK]   Mensagens validadas ($($msgFiles.Count) arquivos, 0 violacoes)."
    Write-Host "Resultado final Mensagens: VALIDADO"
    exit 0
} else {
    Write-Host "[FAIL] Violacoes de protocolo de comunicacao ($($errors.Count)):"
    $errors | ForEach-Object { Write-Host "  - $_" }
    Write-Host "Resultado final Mensagens: FALHOU"
    exit 1
}
