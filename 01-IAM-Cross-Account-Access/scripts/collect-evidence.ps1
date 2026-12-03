# Project 01 — sanitized CLI evidence collector
# Run while the Project01-CrossAccountAuditRole session is active.
# This script does not export STS credentials or the External ID.

$ErrorActionPreference = "Stop"
$region = "ap-southeast-1"
$roleName = "Project01-CrossAccountAuditRole"
$outDir = Join-Path $PSScriptRoot "..\evidence\cli"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$outDir = (Resolve-Path $outDir).Path

function Save-Text {
    param([string]$Name, [scriptblock]$Command)
    $path = Join-Path $outDir $Name
    & $Command 2>&1 | Out-File -FilePath $path -Encoding utf8
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Command for $Name returned exit code $LASTEXITCODE. Review the saved output."
    } else {
        Write-Host "Saved: $path" -ForegroundColor Green
    }
}

Write-Host "`nChecking active AWS identity..." -ForegroundColor Cyan
$identity = aws sts get-caller-identity --query "{Account:Account,Arn:Arn}" --output json
if ($LASTEXITCODE -ne 0) { throw "Unable to retrieve AWS caller identity." }
$identity | Out-File (Join-Path $outDir "00-active-identity.json") -Encoding utf8

$account = (aws sts get-caller-identity --query Account --output text).Trim()
if ($account -ne "666102402326") {
    throw "Expected target account 666102402326, but current account is $account. Activate the dedicated audit-role session first."
}

Save-Text "03-target-role-attached-policies.json" {
    aws iam list-attached-role-policies --role-name $roleName --output json
}
Save-Text "04-target-role-inline-policies.json" {
    aws iam list-role-policies --role-name $roleName --output json
}
Save-Text "05-positive-iam-read-test.txt" {
    aws iam list-roles --max-items 5 --query "Roles[].RoleName" --output json
}

Write-Host "`nEvidence collection completed. Review all files and redact account identifiers if required before publishing." -ForegroundColor Cyan
Write-Host "No STS credential fields or External ID were exported by this script."
