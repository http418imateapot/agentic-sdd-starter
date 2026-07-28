[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$FeatureDirectory,
    [switch]$Ready
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($FeatureDirectory)) {
    throw "Usage: validate-sdd.ps1 [-Ready] <feature-directory>"
}

$requiredFiles = @(
    "requirements.md",
    "sdd.md",
    "implementation-plan.md",
    "test-evidence.md"
)

$requiredHeadings = @{
    "requirements.md" = @(
        "## Problem",
        "## Desired outcome",
        "## Scope",
        "## Acceptance criteria",
        "## Constraints and protected boundaries",
        "## Approval"
    )
    "sdd.md" = @(
        "## Proposed design",
        "## Technical contracts",
        "## Security and privacy",
        "## Test strategy",
        "## Risks"
    )
    "implementation-plan.md" = @(
        "## Do not modify",
        "## Slices",
        "## Required checks",
        "## Rollout and rollback"
    )
    "test-evidence.md" = @(
        "## Acceptance-criterion evidence",
        "## Executed checks",
        "## Unrun checks",
        "## Residual risks and limitations",
        "## Human-review summary"
    )
}

$errors = [System.Collections.Generic.List[string]]::new()
$resolvedDirectory = [System.IO.Path]::GetFullPath($FeatureDirectory)

if (-not (Test-Path -LiteralPath $resolvedDirectory -PathType Container)) {
    throw "Feature directory does not exist: $resolvedDirectory"
}

foreach ($file in $requiredFiles) {
    $path = Join-Path $resolvedDirectory $file
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        $errors.Add("Missing required file: $file")
        continue
    }

    $content = Get-Content -LiteralPath $path -Raw -Encoding UTF8
    foreach ($heading in $requiredHeadings[$file]) {
        if (-not $content.Contains($heading)) {
            $errors.Add("$file is missing heading: $heading")
        }
    }
}

if ($Ready -and $errors.Count -eq 0) {
    $requirements = Get-Content -LiteralPath (Join-Path $resolvedDirectory "requirements.md") -Raw -Encoding UTF8
    $sdd = Get-Content -LiteralPath (Join-Path $resolvedDirectory "sdd.md") -Raw -Encoding UTF8
    $plan = Get-Content -LiteralPath (Join-Path $resolvedDirectory "implementation-plan.md") -Raw -Encoding UTF8
    $evidence = Get-Content -LiteralPath (Join-Path $resolvedDirectory "test-evidence.md") -Raw -Encoding UTF8

    if ($requirements -notmatch '(?m)^- Status: approved\s*$') {
        $errors.Add("requirements.md must contain exactly '- Status: approved'.")
    }
    if ($evidence -notmatch '(?m)^- Gate: ready-for-human\s*$') {
        $errors.Add("test-evidence.md must contain exactly '- Gate: ready-for-human'.")
    }

    $combined = "$requirements`n$sdd`n$plan`n$evidence"
    if ($combined -match '(?im)\b(TBD|TODO)\b|\{\{[A-Z0-9_]+\}\}') {
        $errors.Add("Required documents still contain TBD, TODO, or template placeholders.")
    }
    if ($requirements -match '(?m)^- \[ \] AC-\d+:') {
        $errors.Add("One or more acceptance criteria remain unchecked.")
    }
    if ($plan -match '(?m)^- \[ \] ') {
        $errors.Add("One or more required checks remain unchecked.")
    }
    if ($evidence -match '(?im)\|\s*(not-run|failed)\s*\|') {
        $errors.Add("Test evidence contains a not-run or failed result.")
    }
    if ($evidence -notmatch '(?m)\|\s*\d{4}-\d{2}-\d{2}\s*\|.+\|\s*0\s*\|\s*pass(?:ed)?\s*\|') {
        $errors.Add("Test evidence must record at least one passed command with exit code 0.")
    }
}

if ($errors.Count -gt 0) {
    Write-Error ("SDD validation failed:`n- " + ($errors -join "`n- "))
    exit 1
}

$mode = if ($Ready) { "ready-for-human gate" } else { "document structure" }
Write-Host "PASS: $mode is valid for $resolvedDirectory"
exit 0
