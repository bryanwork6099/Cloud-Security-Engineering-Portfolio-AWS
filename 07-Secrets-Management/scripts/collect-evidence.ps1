[CmdletBinding()]
param(
    [string]$Region = "ap-southeast-1"
)

$ErrorActionPreference = "Continue"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$EvidenceRoot = Join-Path $ProjectRoot "evidence\cli"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$RunPath = Join-Path $EvidenceRoot "run-$Timestamp"

$SecretName = "project07/app/database/credentials"
$KmsAlias = "alias/project07-secrets-key"
$KmsKeyId = "4cc69764-641e-4432-9c0b-4cd3f2a7cd10"
$AppRole = "Project07-Secrets-App-Role"
$RotationRole = "Project07-Secrets-Rotation-Role"
$FunctionName = "Project07-Secrets-Rotation"
$TableName = "project07-synthetic-credential-backend"

New-Item -ItemType Directory -Path $RunPath -Force | Out-Null

function Save-AwsEvidence {
    param(
        [string]$FileName,
        [string[]]$Arguments
    )

    $FilePath = Join-Path $RunPath $FileName

    Write-Host "Collecting $FileName ..."

    $AwsArguments = @($Arguments) + @(
        "--region", $Region,
        "--output", "json",
        "--no-cli-pager"
    )

    $Output = & aws @AwsArguments 2>&1
    $ExitCode = $LASTEXITCODE

    if ($ExitCode -ne 0) {
        $ErrorText = ($Output | Out-String).Trim()
        $ErrorText = $ErrorText -replace '\b\d{12}\b', '<AWS_ACCOUNT_ID>'
        $ErrorText = $ErrorText -replace 'inno-bryan', '<IAM_USER>'

        Set-Content -LiteralPath "$FilePath.error.txt" `
            -Value $ErrorText -Encoding UTF8

        Write-Warning "Collection failed: $FileName"
        return
    }

    $Content = ($Output | Out-String).Trim()

    try {
        $Parsed = $Content | ConvertFrom-Json -ErrorAction Stop
        $Content = $Parsed | ConvertTo-Json -Depth 30
    }
    catch {
        Write-Warning "JSON parsing failed for $FileName"
        Set-Content -LiteralPath "$FilePath.error.txt" `
            -Value "AWS returned output that could not be parsed as JSON." `
            -Encoding UTF8
        return
    }

    $Content = $Content -replace '\b\d{12}\b', '<AWS_ACCOUNT_ID>'
    $Content = $Content -replace 'inno-bryan', '<IAM_USER>'

    Set-Content -LiteralPath $FilePath -Value $Content -Encoding UTF8

    Write-Host "Saved: $FileName"
}

# Identity
Save-AwsEvidence "00-identity.json" @(
    "sts", "get-caller-identity"
)

# Secrets Manager metadata only; never retrieve secret values.
Save-AwsEvidence "01-secret-metadata.json" @(
    "secretsmanager", "describe-secret",
    "--secret-id", $SecretName,
    "--query",
    "{Name:Name,ARN:ARN,KmsKeyId:KmsKeyId,RotationEnabled:RotationEnabled,RotationRules:RotationRules,LastRotatedDate:LastRotatedDate}"
)

# KMS configuration
Save-AwsEvidence "02-kms-key-metadata.json" @(
    "kms", "describe-key",
    "--key-id", $KmsKeyId,
    "--query",
    "KeyMetadata.{KeyId:KeyId,Arn:Arn,KeyState:KeyState,KeyManager:KeyManager,KeyUsage:KeyUsage,Enabled:Enabled,MultiRegion:MultiRegion}"
)

Save-AwsEvidence "03-kms-rotation-status.json" @(
    "kms", "get-key-rotation-status",
    "--key-id", $KmsKeyId
)

Save-AwsEvidence "04-kms-aliases.json" @(
    "kms", "list-aliases",
    "--key-id", $KmsKeyId
)

Save-AwsEvidence "05-kms-key-policy.json" @(
    "kms", "get-key-policy",
    "--key-id", $KmsKeyId,
    "--policy-name", "default"
)

# Application IAM role
Save-AwsEvidence "06-app-role.json" @(
    "iam", "get-role",
    "--role-name", $AppRole
)

Save-AwsEvidence "07-app-role-policy-names.json" @(
    "iam", "list-role-policies",
    "--role-name", $AppRole
)

Save-AwsEvidence "08-app-role-policy.json" @(
    "iam", "get-role-policy",
    "--role-name", $AppRole,
    "--policy-name", "Project07-App-Secret-ReadOnly"
)

# Rotation IAM role
Save-AwsEvidence "09-rotation-role.json" @(
    "iam", "get-role",
    "--role-name", $RotationRole
)

Save-AwsEvidence "10-rotation-role-policy-names.json" @(
    "iam", "list-role-policies",
    "--role-name", $RotationRole
)

Save-AwsEvidence "11-rotation-role-policy.json" @(
    "iam", "get-role-policy",
    "--role-name", $RotationRole,
    "--policy-name", "Project07-Rotation-Lambda-Permissions"
)

# Lambda configuration and resource policy
Save-AwsEvidence "12-lambda-configuration.json" @(
    "lambda", "get-function-configuration",
    "--function-name", $FunctionName
)

Save-AwsEvidence "13-lambda-resource-policy.json" @(
    "lambda", "get-policy",
    "--function-name", $FunctionName
)

# Synthetic DynamoDB backend configuration
Save-AwsEvidence "14-dynamodb-table.json" @(
    "dynamodb", "describe-table",
    "--table-name", $TableName
)

# Secrets Manager CloudTrail management events
Save-AwsEvidence "15-cloudtrail-secretsmanager-events.json" @(
    "cloudtrail", "lookup-events",
    "--lookup-attributes",
    "AttributeKey=EventSource,AttributeValue=secretsmanager.amazonaws.com",
    "--max-results", "20",
    "--query",
    "{Events:Events[].{EventName:EventName,EventTime:EventTime,Username:Username}}"
)

# Lambda log-group configuration, not log event contents
Save-AwsEvidence "16-cloudwatch-log-group.json" @(
    "logs", "describe-log-groups",
    "--log-group-name-prefix", "/aws/lambda/Project07-Secrets-Rotation"
)

$Manifest = @"
Project 07 - CLI Evidence Collection
Collection time: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss zzz")
AWS region: $Region
Evidence directory: evidence/cli/run-$Timestamp

This collection contains configuration metadata and audit records.
Secret values and credential payloads were not requested.
AWS account IDs and the configured IAM username were redacted.

Review every file before publishing.
"@

Set-Content -LiteralPath (Join-Path $RunPath "README.txt") `
    -Value $Manifest -Encoding UTF8

Write-Host "`n========== COLLECTION SUMMARY =========="

$CollectedFiles = @(Get-ChildItem -LiteralPath $RunPath -File)

$CollectedFiles |
    Select-Object Name, Length |
    Format-Table -AutoSize

Write-Host "Evidence directory: $RunPath"
Write-Host "Total output files: $($CollectedFiles.Count)"
Write-Host "Error files: $(@($CollectedFiles | Where-Object { $_.Name -like '*.error.txt' }).Count)"
