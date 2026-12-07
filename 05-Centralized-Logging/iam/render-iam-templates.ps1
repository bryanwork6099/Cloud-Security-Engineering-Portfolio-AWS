$ErrorActionPreference = "Stop"

function Read-RequiredValue {
    param([string]$Prompt)

    do {
        $Value = (Read-Host $Prompt).Trim()
    } while ([string]::IsNullOrWhiteSpace($Value))

    return $Value
}

function Assert-Match {
    param(
        [string]$Value,
        [string]$Pattern,
        [string]$Description
    )

    if ($Value -notmatch $Pattern) {
        throw "Invalid $Description format. No files were rendered."
    }
}

$IamPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$OutputPath = Join-Path $IamPath ".generated"

Write-Host "`nPROJECT 05 IAM TEMPLATE RENDERER" -ForegroundColor Cyan
Write-Host "Values are entered locally and are not written into this script."

$SourceAccountId = Read-RequiredValue "Source AWS account ID (12 digits)"
$ArchiveAccountId = Read-RequiredValue "Archive AWS account ID (12 digits)"
$OrganizationId = Read-RequiredValue "AWS Organization ID"
$AwsRegion = Read-RequiredValue "AWS Region"
$ArchiveBucketName = Read-RequiredValue "Archive S3 bucket name"
$ConfigStagingBucketName = Read-RequiredValue "Config staging S3 bucket name"
$DeploymentPrincipalArn = Read-RequiredValue "Deployment operator IAM user or role ARN"
$SecurityReaderPrincipalArn = Read-RequiredValue "Security reader IAM user or role ARN"
$ArchiveKmsKeyId = Read-RequiredValue "Archive KMS key ID"

Assert-Match $SourceAccountId '^\d{12}$' "source account ID"
Assert-Match $ArchiveAccountId '^\d{12}$' "archive account ID"
Assert-Match $OrganizationId '^o-[a-z0-9]{10,32}$' "organization ID"
Assert-Match $AwsRegion '^[a-z]{2}(-gov)?-[a-z]+-\d$' "AWS region"
Assert-Match $ArchiveBucketName '^(?!\d{1,3}(\.\d{1,3}){3}$)(?!.*\.\.)[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$' "archive bucket name"
Assert-Match $ConfigStagingBucketName '^(?!\d{1,3}(\.\d{1,3}){3}$)(?!.*\.\.)[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$' "Config staging bucket name"
Assert-Match $DeploymentPrincipalArn '^arn:aws:iam::\d{12}:(user|role)/[A-Za-z0-9+=,.@_/-]+$' "deployment principal ARN"
Assert-Match $SecurityReaderPrincipalArn '^arn:aws:iam::\d{12}:(user|role)/[A-Za-z0-9+=,.@_/-]+$' "security reader principal ARN"
Assert-Match $ArchiveKmsKeyId '^(?:[0-9a-fA-F-]{36}|mrk-[0-9a-fA-F-]{32})$' "KMS key ID"

if ($SourceAccountId -eq $ArchiveAccountId) {
    throw "Source and archive account IDs must be different."
}

$Replacements = @{
    "__SOURCE_ACCOUNT_ID__" = $SourceAccountId
    "__ARCHIVE_ACCOUNT_ID__" = $ArchiveAccountId
    "__ORGANIZATION_ID__" = $OrganizationId
    "__AWS_REGION__" = $AwsRegion
    "__ARCHIVE_BUCKET_NAME__" = $ArchiveBucketName
    "__CONFIG_STAGING_BUCKET_NAME__" = $ConfigStagingBucketName
    "__DEPLOYMENT_PRINCIPAL_ARN__" = $DeploymentPrincipalArn
    "__SECURITY_READER_PRINCIPAL_ARN__" = $SecurityReaderPrincipalArn
    "__ARCHIVE_KMS_KEY_ID__" = $ArchiveKmsKeyId
}

$TemplateNames = @(
    "archive-role-permissions.json",
    "centralized-logging-trust.json",
    "deployment-operator-permissions.json",
    "deployment-operator-trust.json",
    "log-archive-reader-permissions.json",
    "log-archive-reader-trust.json",
    "security-reader-permissions.json",
    "security-reader-trust.json",
    "user-assume-project05-roles.json"
)

New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null

$Results = @()

foreach ($Name in $TemplateNames) {
    $SourcePath = Join-Path $IamPath $Name
    $DestinationPath = Join-Path $OutputPath $Name

    if (-not (Test-Path -LiteralPath $SourcePath -PathType Leaf)) {
        throw "Missing IAM template: $Name"
    }

    $Content = [System.IO.File]::ReadAllText($SourcePath)

    foreach ($Token in $Replacements.Keys) {
        $Content = $Content.Replace($Token, $Replacements[$Token])
    }

    if ($Content -match '__[A-Z0-9_]+__') {
        throw "Unresolved placeholder in $Name. Rendering stopped."
    }

    try {
        $null = ConvertFrom-Json -InputObject $Content -ErrorAction Stop
    }
    catch {
        throw "Generated JSON validation failed for $Name. Rendering stopped."
    }

    $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($DestinationPath, $Content, $Utf8NoBom)

    $Results += [PSCustomObject]@{
        File = $Name
        JSON = "PASS"
        RemainingPlaceholders = 0
    }
}

Write-Host "`n========== GENERATED IAM POLICY VALIDATION ==========" -ForegroundColor Cyan
$Results | Format-Table -AutoSize

Write-Host "Generated files: $($Results.Count)" -ForegroundColor Green
Write-Host "Output directory: iam\.generated"
Write-Host "No AWS resources or IAM policies were modified."