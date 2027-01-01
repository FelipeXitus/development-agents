[CmdletBinding()]
param(
    [switch]$WriteReport,
    [switch]$Strict,
    [string]$ReportPath = "docs/knowledge/token-optimization-report.md",
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

function Measure-MdFile {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return @{ Lines = 0; Chars = 0; Tokens = 0 } }
    $raw = Get-Content -LiteralPath $Path -Raw
    if ($null -eq $raw) { $raw = "" }
    $lines = if ($raw.Length -eq 0) { 0 } else { ($raw -split "`r?`n").Count }
    $tokens = [int][Math]::Ceiling($raw.Length / 4.0)
    return @{ Lines = $lines; Chars = $raw.Length; Tokens = $tokens }
}

# 1. Camada always_on (AGENTS.md + .agents/rules/*.md)
$alwaysOnFiles = @()
if (Test-Path -LiteralPath (Join-Path $RepoRoot "AGENTS.md")) {
    $alwaysOnFiles += Get-Item -LiteralPath (Join-Path $RepoRoot "AGENTS.md")
}
$alwaysOnFiles += Get-ChildItem -Path (Join-Path $RepoRoot ".agents/rules") -Filter "*.md" -ErrorAction SilentlyContinue
$aoLines = 0; $aoTokens = 0
foreach ($f in $alwaysOnFiles) {
    $m = Measure-MdFile $f.FullName
    $aoLines += $m.Lines; $aoTokens += $m.Tokens
}

# 2. Memoria Nivel 1 (Global)
$l1 = Measure-MdFile (Join-Path $RepoRoot "docs/memory/global-memory.md")

# 3. Skills e Memorias Nivel 2
$skillsDir = Join-Path $RepoRoot ".agents/skills"
$skills = Get-ChildItem -Path $skillsDir -Directory -ErrorAction SilentlyContinue | Where-Object {
    Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md")
} | Sort-Object Name

$skillRows = @()
$l2TotalTokens = 0
$skillTotalTokens = 0
$warnings = @()

foreach ($s in $skills) {
    $skM = Measure-MdFile (Join-Path $s.FullName "SKILL.md")
    $l2M = Measure-MdFile (Join-Path $s.FullName "references/agent-memory.md")
    $skillTotalTokens += $skM.Tokens
    $l2TotalTokens += $l2M.Tokens
    if ($skM.Tokens -gt 1800) { $warnings += "SKILL.md de '$($s.Name)' excede 1800 tokens (~$($skM.Tokens))." }
    if ($l2M.Tokens -gt 500)  { $warnings += "agent-memory.md de '$($s.Name)' excede 500 tokens (~$($l2M.Tokens))." }
    $skillRows += [PSCustomObject]@{
        Agent       = $s.Name
        SkillLines  = $skM.Lines
        SkillTokens = $skM.Tokens
        L2Lines     = $l2M.Lines
        L2Tokens    = $l2M.Tokens
    }
}

$avgSkillTokens = if ($skills.Count -gt 0) { [int][Math]::Round($skillTotalTokens / $skills.Count) } else { 0 }
$avgL2Tokens = if ($skills.Count -gt 0) { [int][Math]::Round($l2TotalTokens / $skills.Count) } else { 0 }

if ($aoTokens -gt 3500) { $warnings += "Camada always_on excede meta de 3500 tokens (~$aoTokens)." }
if ($l1.Tokens -gt 1200) { $warnings += "Memoria Nivel 1 excede meta de 1200 tokens (~$($l1.Tokens))." }

# 4. Indice da Base de Conhecimento
$kbPath = Join-Path $RepoRoot "docs/knowledge/knowledge-index.json"
$kbDocs = 0; $kbTokens = 0
if (Test-Path -LiteralPath $kbPath) {
    $kb = Get-Content -LiteralPath $kbPath -Raw | ConvertFrom-Json
    $kbDocs = [int]$kb.documentCount
    $kbTokens = [int]$kb.totalEstTokens
}

$typicalRagTokens = 450
$ragSavings = if ($kbTokens -gt 0) { [Math]::Round((1 - ([Math]::Min($typicalRagTokens, $kbTokens) / $kbTokens)) * 100, 1) } else { 0 }

Write-Host "=== Relatorio de Otimizacao de Tokens (agente-knowledge-rag) ==="
Write-Host "always_on ($($alwaysOnFiles.Count) arquivos): $aoLines linhas | ~$aoTokens tokens (meta <= 3500)"
Write-Host "Nivel 1 Global         : $($l1.Lines) linhas | ~$($l1.Tokens) tokens (meta <= 1200)"
Write-Host "Skills ativas ($($skills.Count))      : media ~$avgSkillTokens tokens/skill (meta <= 1800)"
Write-Host "Nivel 2 (Especializada): media ~$avgL2Tokens tokens/agente (meta <= 500)"
Write-Host "Base indexada ($kbDocs docs): ~$kbTokens tokens totais | consulta top-5 (~$typicalRagTokens tokens) -> economia ~${ragSavings}%"

if ($warnings.Count -gt 0) {
    Write-Host ""
    Write-Host "[WARN] Alertas de orcamento:"
    $warnings | ForEach-Object { Write-Host "  - $_" }
} else {
    Write-Host "[OK]   Todas as camadas dentro do orcamento-alvo de tokens."
}

if ($WriteReport) {
    $today = Get-Date -Format "yyyy-MM-dd"
    $aoStatus = if ($aoTokens -le 3500) { "Dentro da Meta" } else { "Acima da Meta" }
    $l1Status = if ($l1.Tokens -le 1200) { "Dentro da Meta" } else { "Acima da Meta" }
    $skStatus = if ($avgSkillTokens -le 1800) { "Dentro da Meta" } else { "Acima da Meta" }
    $l2Status = if ($avgL2Tokens -le 500) { "Dentro da Meta" } else { "Acima da Meta" }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("# Relatório de Otimização de Tokens e Conhecimento")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("- **Data da Medição:** $today")
    [void]$sb.AppendLine("- **Responsável:** ``agente-knowledge-rag``")
    [void]$sb.AppendLine("- **Método:** Estimativa determinística ``ceil(caracteres / 4)`` via ``token-budget-report.ps1``")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("---")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("## 1. Consumo Medido por Camada")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("| Camada | Arquivos | Linhas | Tokens Estimados | Meta | Status |")
    [void]$sb.AppendLine("| --- | --- | --- | --- | --- | --- |")
    [void]$sb.AppendLine("| ``always_on`` (``AGENTS.md`` + ``.agents/rules/``) | $($alwaysOnFiles.Count) | $aoLines | ~$aoTokens | <= 3.500 | $aoStatus |")
    [void]$sb.AppendLine("| Memória Nível 1 (``global-memory.md``) | 1 | $($l1.Lines) | ~$($l1.Tokens) | <= 1.200 | $l1Status |")
    [void]$sb.AppendLine("| Skills ativas (média ``SKILL.md``) | $($skills.Count) | — | ~$avgSkillTokens / skill | <= 1.800 | $skStatus |")
    [void]$sb.AppendLine("| Memórias Nível 2 (média ``agent-memory.md``) | $($skills.Count) | — | ~$avgL2Tokens / agente | <= 500 | $l2Status |")
    [void]$sb.AppendLine("| Base indexada total (``knowledge-index.json``) | $kbDocs | — | ~$kbTokens | Sob demanda (RAG) | Validado |")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("## 2. Detalhamento por Agente Ativo (Progressive Disclosure)")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("| Agente | ``SKILL.md`` (linhas / tokens) | Memória Nível 2 (linhas / tokens) |")
    [void]$sb.AppendLine("| --- | --- | --- |")
    foreach ($r in $skillRows) {
        [void]$sb.AppendLine("| ``$($r.Agent)`` | $($r.SkillLines) / ~$($r.SkillTokens) | $($r.L2Lines) / ~$($r.L2Tokens) |")
    }
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("## 3. Ganho com Recuperação Seletiva (RAG Local)")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("- **Leitura completa da base documental:** ~$kbTokens tokens ($kbDocs documentos ativos).")
    [void]$sb.AppendLine("- **Pacote seletivo típico via ``retrieve-context.ps1`` (top-5 trechos):** ~$typicalRagTokens tokens.")
    [void]$sb.AppendLine("- **Economia estimada por delegação:** **~${ragSavings}%** de tokens de contexto documental.")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("## 4. Alertas e Recomendações")
    [void]$sb.AppendLine("")
    if ($warnings.Count -eq 0) {
        [void]$sb.AppendLine("- Nenhum alerta de orçamento: todas as camadas estão dentro das metas definidas.")
    } else {
        foreach ($w in $warnings) {
            [void]$sb.AppendLine("- $w")
        }
    }

    $destFull = Join-Path $RepoRoot $ReportPath
    $destDir = Split-Path -Parent $destFull
    New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    Set-Content -LiteralPath $destFull -Value $sb.ToString().TrimEnd() -Encoding UTF8
    Write-Host "[OK]   Relatorio salvo em: $ReportPath"
}
if ($Strict -and $warnings.Count -gt 0) {
    Write-Host "[FAIL] Modo -Strict ativado: $($warnings.Count) alerta(s) de orcamento de tokens."
    exit 1
}
exit 0
