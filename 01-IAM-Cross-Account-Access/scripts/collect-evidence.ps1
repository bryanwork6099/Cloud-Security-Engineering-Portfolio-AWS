# Project 01 - sanitized CLI evidence collector
# Run while the Project01-CrossAccountAuditRole session is active.
# Set PROJECT01_TARGET_ACCOUNT_ID in the current PowerShell session first.
# This script does not export STS credentials or the External ID.

$ErrorActionPreference = "Stop"
$region = "ap-southeast-1"
$roleName = "Project01-CrossAccountAuditRole"
$placeholderAccount = "222222222222"
$expectedAccount = $env:PROJECT01_TARGET_ACCOUNT_ID

if ([string]::IsNullOrWhiteSpace($expectedAccount) -or $expectedAccount -notmatch '^\d{12}$') {
    throw "Set PROJECT01_TARGET_ACCOUNT_ID to the real 12-digit target account ID in this PowerShell session."
}

$outDir = Join-Path $PSScriptRoot "..\evidence\cli"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$outDir = (Resolve-Path $outDir).Path

function Save-Text {
    param([string]$Name, [scriptblock]$Command)

    $path = Join-Path $outDir $Name
    $output = (& $Command 2>&1 | Out-String)
    $exitCode = $LASTEXITCODE

    # Replace the real target account ID before writing evidence.
    $output = $output.Replace($expectedAccount, $placeholderAccount)

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($path, $output, $utf8NoBom)

    if ($exitCode -ne 0) {
        Write-Warning "Command for $Name returned exit code $exitCode. Review the saved output."
    }
    else {
        Write-Host "Saved sanitized evidence: $path" -ForegroundColor Green
    }
}

Write-Host "`nChecking active AWS identity..." -ForegroundColor Cyan

$identityRaw = aws sts get-caller-identity --output json
if ($LASTEXITCODE -ne 0) {
    throw "Unable to retrieve AWS caller identity."
}

$identityObject = $identityRaw | ConvertFrom-Json

if ($identityObject.Account -ne $expectedAccount) {
    throw "Account mismatch. The active AWS identity is not the configured target account. No evidence was collected."
}

# Sanitize the identity before saving it.
$identitySanitized = ($identityRaw -join "`n").Replace(
    $expectedAccount,
    $placeholderAccount
)

$identityPath = Join-Path $outDir "00-active-identity.json"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText(
    $identityPath,
    $identitySanitized,
    $utf8NoBom
)

Write-Host "Saved sanitized evidence: $identityPath" -ForegroundColor Green

Save-Text "03-target-role-attached-policies.json" {
    aws iam list-attached-role-policies --role-name $roleName --output json
}

Save-Text "04-target-role-inline-policies.json" {
    aws iam list-role-policies --role-name $roleName --output json
}

Save-Text "05-positive-iam-read-test.txt" {
    aws iam list-roles --max-items 5 --query "Roles[].RoleName" --output json
}

Write-Host "`nEvidence collection completed." -ForegroundColor Cyan
Write-Host "Review all generated evidence before publishing."
Write-Host "The target account ID was replaced with $placeholderAccount."
Write-Host "No STS credential fields or External ID were exported."