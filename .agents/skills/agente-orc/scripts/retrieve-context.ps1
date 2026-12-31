[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Query,

    [ValidateSet("all", "architecture", "agents", "memory", "orchestration", "requirements")]
    [string]$Scope = "all",

    [int]$MaxResults = 5,

    [int]$ContextLines = 2,

    [switch]$IncludeArchive,

    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

$scopeMap = @{
    "architecture"  = @("docs\architecture")
    "agents"        = @("docs\agents", ".agents\rules", ".agents\skills")
    "memory"        = @("docs\memory")
    "orchestration" = @("docs\orchestration")
    "requirements"  = @("requirements")
    "all"           = @("AGENTS.md", "requirements", "docs\agents", "docs\memory", "docs\architecture", "docs\orchestration")
}

$terms = ($Query -split '\s+' | Where-Object { $_.Length -ge 2 } | ForEach-Object { $_.ToLowerInvariant() } | Select-Object -Unique)
if ($terms.Count -eq 0) {
    Write-Error "Informe ao menos um termo de busca com 2+ caracteres em -Query."
    exit 1
}

$files = @()
foreach ($rel in $scopeMap[$Scope]) {
    $full = Join-Path $RepoRoot $rel
    if (-not (Test-Path -LiteralPath $full)) { continue }
    $item = Get-Item -LiteralPath $full
    if ($item.PSIsContainer) {
        $found = Get-ChildItem -Path $full -Recurse -File -Include "*.md", "*.dsl", "*.yml", "*.yaml" -ErrorAction SilentlyContinue
        $files += $found
    } else {
        $files += $item
    }
}

$files = $files | Where-Object {
    ($IncludeArchive -or ($_.FullName -notmatch '\\docs\\memory\\tasks\\archive\\')) -and
    ($_.FullName -notmatch '\\docs\\architecture\\diagrams\\exports\\')
} | Sort-Object FullName -Unique

$results = @()

foreach ($file in $files) {
    $lines = Get-Content -LiteralPath $file.FullName -ErrorAction SilentlyContinue
    if (-not $lines) { continue }

    $fileTextLower = ($lines -join "`n").ToLowerInvariant()
    $matchedTerms = @()
    $score = 0
    foreach ($t in $terms) {
        $escaped = [regex]::Escape($t)
        $cnt = [regex]::Matches($fileTextLower, $escaped).Count
        if ($cnt -gt 0) {
            $matchedTerms += $t
            # Bonus por diversidade de termos + ocorrencias limitadas para evitar vies de arquivos longos
            $score += 10 + [Math]::Min($cnt, 5)
        }
    }

    if ($score -eq 0) { continue }

    # Localiza a melhor linha de ancora (maior numero de termos na mesma linha)
    $bestIdx = 0
    $bestLineScore = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $lineLower = $lines[$i].ToLowerInvariant()
        $ls = 0
        foreach ($t in $terms) {
            if ($lineLower.Contains($t)) { $ls++ }
        }
        if ($ls -gt $bestLineScore) {
            $bestLineScore = $ls
            $bestIdx = $i
        }
    }

    $startIdx = [Math]::Max(0, $bestIdx - $ContextLines)
    $endIdx = [Math]::Min($lines.Count - 1, $bestIdx + $ContextLines)
    $snippet = ($lines[$startIdx..$endIdx] -join "`n")

    $relPath = $file.FullName.Replace($RepoRoot + "\", "").Replace("\", "/")
    $results += [PSCustomObject]@{
        Score        = $score
        MatchedTerms = ($matchedTerms -join ", ")
        Path         = $relPath
        StartLine    = $startIdx + 1
        EndLine      = $endIdx + 1
        Snippet      = $snippet
    }
}

$top = $results | Sort-Object -Property @{ Expression = "Score"; Descending = $true }, Path | Select-Object -First $MaxResults

Write-Host "=== RAG Local Deterministico (retrieve-context) ==="
Write-Host "Query: `"$Query`" | Scope: $Scope | Arquivos varridos: $($files.Count) | Retornados: $($top.Count)/$($results.Count)"
Write-Host ""

if ($top.Count -eq 0) {
    Write-Host "[INFO] Nenhum trecho relevante encontrado para a consulta."
    exit 0
}

$rank = 1
foreach ($r in $top) {
    Write-Host "[$rank] $($r.Path)#L$($r.StartLine)-L$($r.EndLine) (score=$($r.Score); termos: $($r.MatchedTerms))"
    Write-Host "---"
    Write-Host $r.Snippet
    Write-Host ""
    $rank++
}
exit 0
