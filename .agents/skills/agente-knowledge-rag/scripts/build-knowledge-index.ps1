[CmdletBinding()]
param(
    [string]$RepoRoot = (Get-Location).Path,
    [string]$OutputPath = "docs/knowledge/knowledge-index.json"
)

$ErrorActionPreference = "Stop"

$targets = @(
    @{ Path = "AGENTS.md"; Domain = "governance" },
    @{ Path = "requirements"; Domain = "product" },
    @{ Path = "docs/agents"; Domain = "agents" },
    @{ Path = "docs/memory"; Domain = "memory" },
    @{ Path = "docs/knowledge"; Domain = "knowledge" },
    @{ Path = "docs/architecture"; Domain = "architecture" },
    @{ Path = "docs/database"; Domain = "database" },
    @{ Path = "docs/design"; Domain = "design" },
    @{ Path = "docs/orchestration"; Domain = "orchestration" },
    @{ Path = "docs/governance"; Domain = "governance" },
    @{ Path = "docs/tech-health"; Domain = "tech-health" },
    @{ Path = "docs/performance"; Domain = "performance" },
    @{ Path = "docs/evals"; Domain = "evals" },
    @{ Path = "docs/functional"; Domain = "functional" }
)

$entries = @()
$totalTokens = 0

foreach ($t in $targets) {
    $full = Join-Path $RepoRoot $t.Path
    if (-not (Test-Path -LiteralPath $full)) { continue }
    $item = Get-Item -LiteralPath $full
    $files = if ($item.PSIsContainer) {
        Get-ChildItem -Path $full -Recurse -File -Include "*.md", "*.dsl" -ErrorAction SilentlyContinue
    } else {
        @($item)
    }

    foreach ($f in $files) {
        if ($f.FullName -match '[\\/]docs[\\/]memory[\\/]tasks[\\/]archive[\\/]' -or
            $f.FullName -match '[\\/]docs[\\/]architecture[\\/]diagrams[\\/]exports[\\/]') {
            continue
        }

        $raw = Get-Content -LiteralPath $f.FullName -Raw -ErrorAction SilentlyContinue
        if ($null -eq $raw) { $raw = "" }
        $lines = if ($raw.Length -eq 0) { 0 } else { ($raw -split "`r?`n").Count }
        $tokens = [int][Math]::Ceiling($raw.Length / 4.0)
        $totalTokens += $tokens

        $hash = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        $headings = @()
        foreach ($m in [regex]::Matches($raw, '(?m)^#{1,3}\s+(.+)$')) {
            $headings += $m.Groups[1].Value.Trim()
        }

        $rel = [regex]::Replace($f.FullName, '^' + [regex]::Escape($RepoRoot) + '[\\/]', '').Replace('\', '/')
        $entries += [ordered]@{
            path            = $rel
            domain          = $t.Domain
            lines           = $lines
            chars           = $raw.Length
            estimatedTokens = $tokens
            sha256          = $hash
            headings        = ($headings | Select-Object -First 8)
            lastModifiedUtc = $f.LastWriteTimeUtc.ToString("yyyy-MM-ddTHH:mm:ssZ")
        }
    }
}

$entries = $entries | Sort-Object { $_.path }

$indexObj = [ordered]@{
    schemaVersion   = "1.0"
    generatedAtUtc  = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    generator       = "agente-knowledge-rag/scripts/build-knowledge-index.ps1"
    documentCount   = $entries.Count
    totalEstTokens  = $totalTokens
    cacheStrategy   = "sha256-content-hash"
    ragLayers       = @("context7-external-docs", "serena-code-symbols", "local-deterministic-index", "pgvector-hybrid-planned-phase2")
    documents       = $entries
}

$destFull = Join-Path $RepoRoot $OutputPath
$destDir = Split-Path -Parent $destFull
New-Item -ItemType Directory -Path $destDir -Force | Out-Null

$json = $indexObj | ConvertTo-Json -Depth 6
Set-Content -LiteralPath $destFull -Value $json -Encoding UTF8

Write-Host "=== Indice de Conhecimento Gerado (agente-knowledge-rag) ==="
Write-Host "[OK] Arquivo: $OutputPath"
Write-Host "[OK] Documentos indexados: $($entries.Count) | Tokens totais estimados: ~$totalTokens"
exit 0
