[CmdletBinding()]
param(
    [string]$FeatureId,
    [string]$Title,
    [string]$Requester,
    [string]$Problem,
    [string]$Users,
    [string]$Outcome,
    [string]$InScope,
    [string]$OutOfScope,
    [string]$Constraints,
    [string]$OutputRoot,
    [switch]$NonInteractive,
    [switch]$Force
)

$ErrorActionPreference = "Stop"

function Read-Value {
    param(
        [string]$Current,
        [string]$Prompt,
        [string]$Default = ""
    )

    if (-not [string]::IsNullOrWhiteSpace($Current)) {
        return $Current.Trim()
    }
    if ($NonInteractive) {
        return $Default
    }

    $suffix = if ($Default) { " [$Default]" } else { "" }
    $value = Read-Host "$Prompt$suffix"
    if ([string]::IsNullOrWhiteSpace($value)) {
        return $Default
    }
    return $value.Trim()
}

function Render-Template {
    param(
        [string]$Source,
        [string]$Destination,
        [hashtable]$Values
    )

    $content = Get-Content -LiteralPath $Source -Raw -Encoding UTF8
    foreach ($key in $Values.Keys) {
        $content = $content.Replace("{{${key}}}", [string]$Values[$key])
    }
    Set-Content -LiteralPath $Destination -Value $content -Encoding UTF8
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$templateRoot = Join-Path $repoRoot "templates"
if ([string]::IsNullOrWhiteSpace($OutputRoot)) {
    $OutputRoot = Join-Path $repoRoot "specs"
}

Write-Host "Agentic SDD feature initializer"
Write-Host "The generated requirement remains draft until a human approves it."

$FeatureId = Read-Value $FeatureId "Feature ID (lowercase letters, numbers, hyphens)" "001-example"
$Title = Read-Value $Title "Feature title" "Example feature"
$Requester = Read-Value $Requester "Requester or owner" "TBD"
$Problem = Read-Value $Problem "What problem happens today?" "TBD"
$Users = Read-Value $Users "Who is affected and what is the current behavior?" "TBD"
$Outcome = Read-Value $Outcome "What observable outcome counts as success?" "TBD"
$InScope = Read-Value $InScope "What is in scope?" "TBD"
$OutOfScope = Read-Value $OutOfScope "What is explicitly out of scope?" "TBD"
$Constraints = Read-Value $Constraints "Important interface, data, security, deadline, or compatibility constraints" "TBD"

if ($FeatureId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
    throw "Feature ID must contain lowercase letters, numbers, and single hyphens only."
}

$resolvedOutputRoot = [System.IO.Path]::GetFullPath($OutputRoot)
$featureDirectory = Join-Path $resolvedOutputRoot $FeatureId

if (Test-Path -LiteralPath $featureDirectory) {
    if (-not $Force) {
        throw "Feature directory already exists: $featureDirectory. Use -Force to overwrite the generated documents."
    }
} else {
    New-Item -ItemType Directory -Path $featureDirectory -Force | Out-Null
}

$values = @{
    FEATURE_ID   = $FeatureId
    TITLE        = $Title
    REQUESTER    = $Requester
    DATE         = (Get-Date -Format "yyyy-MM-dd")
    PROBLEM      = $Problem
    USERS        = $Users
    OUTCOME      = $Outcome
    IN_SCOPE     = $InScope
    OUT_OF_SCOPE = $OutOfScope
    CONSTRAINTS  = $Constraints
}

$files = @(
    "requirements.md",
    "sdd.md",
    "implementation-plan.md",
    "test-evidence.md"
)

foreach ($file in $files) {
    $destination = Join-Path $featureDirectory $file
    if ((Test-Path -LiteralPath $destination) -and (-not $Force)) {
        throw "Refusing to overwrite existing file: $destination"
    }
    Render-Template (Join-Path $templateRoot $file) $destination $values
}

Write-Host ""
Write-Host "Created: $featureDirectory"
Write-Host "Next:"
Write-Host "1. Ask an agent to refine requirements.md with you."
Write-Host "2. Change 'Status: draft' to 'Status: approved' only after human confirmation."
Write-Host "3. Complete the SDD and plan before implementation."
Write-Host "4. Run scripts\validate-sdd.bat --ready `"$featureDirectory`" before proposing a PR."
