[CmdletBinding()]
param(
    [ValidateSet("version", "validate", "inspect", "export", "all")]
    [string]$Action = "all",

    [string]$Workspace = "docs/architecture/diagrams/c4/workspace.dsl",

    [string]$Output = "docs/architecture/diagrams/exports",

    [string]$Format = "mermaid",

    [string]$StructurizrWar = $(if ($env:STRUCTURIZR_WAR) { $env:STRUCTURIZR_WAR } else { "C:\Tools\Structurizr\structurizr.war" })
)

$ErrorActionPreference = "Stop"

function Test-Prerequisites {
    if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
        Write-Error "Java nao encontrado no PATH. Instale o JDK e tente novamente."
        exit 2
    }

    if (-not (Test-Path -LiteralPath $StructurizrWar)) {
        Write-Error "Structurizr WAR nao encontrado em: $StructurizrWar (defina -StructurizrWar ou `$env:STRUCTURIZR_WAR)."
        exit 2
    }

    if ($Action -ne "version" -and -not (Test-Path -LiteralPath $Workspace)) {
        Write-Error "Arquivo DSL nao encontrado em: $Workspace"
        exit 2
    }
}

function Get-JavaExtraArgs {
    # Java 26+ emite warning de mutacao reflexiva de campo final no Jackson embutido no Structurizr.
    try {
        $prevPref = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        $versionOutput = & java -version 2>&1 | Out-String
        $ErrorActionPreference = $prevPref
        if ($versionOutput -match '"(\d+)') {
            $major = [int]$Matches[1]
            if ($major -ge 26) {
                return @("--enable-final-field-mutation=ALL-UNNAMED")
            }
        }
    } catch {
        # Prossegue sem flag extra caso nao consiga detectar a versao
    }
    return @()
}

function Invoke-Structurizr {
    param(
        [string[]]$Arguments,
        [string]$Label
    )

    Write-Host "=== Structurizr: $Label ==="
    $javaArgs = @()
    $javaArgs += Get-JavaExtraArgs
    $javaArgs += @("-jar", $StructurizrWar)
    $javaArgs += $Arguments

    $prevPref = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & java @javaArgs 2>&1 | ForEach-Object { Write-Host "$_" }
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prevPref

    Write-Host "ExitCode ($Label): $code"
    Write-Host ""
    return [int]$code
}

Test-Prerequisites

switch ($Action) {
    "version" {
        $code = Invoke-Structurizr -Arguments @("version") -Label "version"
        exit $code
    }
    "validate" {
        $code = Invoke-Structurizr -Arguments @("validate", "-workspace", $Workspace) -Label "validate"
        exit $code
    }
    "inspect" {
        $code = Invoke-Structurizr -Arguments @("inspect", "-workspace", $Workspace) -Label "inspect"
        exit $code
    }
    "export" {
        if (-not (Test-Path -LiteralPath $Output)) {
            New-Item -ItemType Directory -Path $Output -Force | Out-Null
        }
        $code = Invoke-Structurizr -Arguments @("export", "-workspace", $Workspace, "-format", $Format, "-output", $Output) -Label "export"
        exit $code
    }
    "all" {
        $vCode = Invoke-Structurizr -Arguments @("version") -Label "version"
        if ($vCode -ne 0) { exit $vCode }

        $valCode = Invoke-Structurizr -Arguments @("validate", "-workspace", $Workspace) -Label "validate"
        if ($valCode -ne 0) {
            Write-Error "Validacao DSL falhou (exit code $valCode). Exportacao cancelada."
            exit $valCode
        }

        $inspCode = Invoke-Structurizr -Arguments @("inspect", "-workspace", $Workspace) -Label "inspect"

        if (-not (Test-Path -LiteralPath $Output)) {
            New-Item -ItemType Directory -Path $Output -Force | Out-Null
        }
        $expCode = Invoke-Structurizr -Arguments @("export", "-workspace", $Workspace, "-format", $Format, "-output", $Output) -Label "export"
        if ($expCode -ne 0) { exit $expCode }

        Write-Host "=== Resumo ==="
        Write-Host "validate: PASS (0)"
        if ($inspCode -eq 0) {
            Write-Host "inspect : PASS (0)"
        } else {
            Write-Host "inspect : FINDINGS ($inspCode) - revisar apontamentos acima"
        }
        Write-Host "export  : PASS (0) -> $Output"
        exit 0
    }
}
