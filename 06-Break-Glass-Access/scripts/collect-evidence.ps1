[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

# Resolve the authenticated AWS account dynamically
$AccountId = (& aws sts get-caller-identity --query Account --output text 2>$null)
$StsExitCode = $LASTEXITCODE

if ($StsExitCode -ne 0 -or $AccountId -notmatch '^\d{12}$') {
    throw "Unable to resolve a valid AWS account ID from the active AWS identity."
}

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$TerraformPath = Join-Path $ProjectRoot "terraform"
$EvidenceRoot = Join-Path $ProjectRoot "evidence\cli"

$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$RunPath = Join-Path $EvidenceRoot "run-$Timestamp"

New-Item -ItemType Directory -Path $RunPath -Force | Out-Null

function Save-AwsEvidence {
    param(
        [Parameter(Mandatory)]
        [string]$FileName,

        [Parameter(Mandatory)]
        [string[]]$Arguments
    )

    Write-Host "Collecting $FileName" -ForegroundColor Cyan

    $Output = & aws @Arguments 2>&1
    $ExitCode = $LASTEXITCODE

    if ($ExitCode -ne 0) {
        throw "AWS CLI command failed for $FileName. Exit code: $ExitCode"
    }

    $OutputText = ($Output | Out-String).Trim()
    $Destination = Join-Path $RunPath $FileName

    [System.IO.File]::WriteAllText(
        $Destination,
        $OutputText + [Environment]::NewLine,
        [System.Text.UTF8Encoding]::new($false)
    )
}

function Save-TextEvidence {
    param(
        [Parameter(Mandatory)]
        [string]$FileName,

        [Parameter(Mandatory)]
        [string]$Content
    )

    [System.IO.File]::WriteAllText(
        (Join-Path $RunPath $FileName),
        $Content + [Environment]::NewLine,
        [System.Text.UTF8Encoding]::new($false)
    )
}

Write-Host "`n========== PROJECT 06 EVIDENCE COLLECTION ==========" -ForegroundColor Cyan
Write-Host "Output: $RunPath"

# AWS identity (account and caller ARN only)
Save-AwsEvidence "01-identity.json" @(
    "sts", "get-caller-identity",
    "--query", "{Account:Account,Arn:Arn}",
    "--output", "json"
)

# CloudTrail configuration and delivery status
Save-AwsEvidence "02-cloudtrail-trail.json" @(
    "cloudtrail", "describe-trails",
    "--trail-name-list", "project06-breakglass-trail",
    "--output", "json"
)

Save-AwsEvidence "03-cloudtrail-status.json" @(
    "cloudtrail", "get-trail-status",
    "--name", "project06-breakglass-trail",
    "--output", "json"
)

Save-AwsEvidence "04-cloudtrail-selectors.json" @(
    "cloudtrail", "get-event-selectors",
    "--trail-name", "project06-breakglass-trail",
    "--output", "json"
)

# S3 audit bucket security configuration
$Bucket = "project06-breakglass-audit-$AccountId"

Save-AwsEvidence "05-s3-public-access-block.json" @(
    "s3api", "get-public-access-block",
    "--bucket", $Bucket,
    "--output", "json"
)

Save-AwsEvidence "06-s3-versioning.json" @(
    "s3api", "get-bucket-versioning",
    "--bucket", $Bucket,
    "--output", "json"
)

Save-AwsEvidence "07-s3-encryption.json" @(
    "s3api", "get-bucket-encryption",
    "--bucket", $Bucket,
    "--output", "json"
)

# CloudWatch log group and metric filters
Save-AwsEvidence "08-cloudwatch-log-group.json" @(
    "logs", "describe-log-groups",
    "--log-group-name-prefix", "/aws/cloudtrail/project06-breakglass",
    "--output", "json"
)

Save-AwsEvidence "09-cloudwatch-metric-filters.json" @(
    "logs", "describe-metric-filters",
    "--log-group-name", "/aws/cloudtrail/project06-breakglass",
    "--output", "json"
)

# CloudWatch alarms
Save-AwsEvidence "10-cloudwatch-alarms.json" @(
    "cloudwatch", "describe-alarms",
    "--alarm-names",
    "Project06-CloudTrail-Configuration-Changes",
    "Project06-Console-Login-Failures",
    "Project06-IAM-Policy-Changes",
    "--output", "json"
)

# Emergency role configuration
Save-AwsEvidence "11-emergency-role.json" @(
    "iam", "get-role",
    "--role-name", "Project06-BreakGlass-Emergency-Role",
    "--output", "json"
)

Save-AwsEvidence "12-emergency-role-policies.json" @(
    "iam", "list-attached-role-policies",
    "--role-name", "Project06-BreakGlass-Emergency-Role",
    "--output", "json"
)

# CloudTrail delivery role configuration
Save-AwsEvidence "13-cloudtrail-delivery-role.json" @(
    "iam", "get-role",
    "--role-name", "Project06-CloudTrail-CloudWatchLogs-Role",
    "--output", "json"
)

Save-AwsEvidence "14-cloudtrail-delivery-policies.json" @(
    "iam", "list-attached-role-policies",
    "--role-name", "Project06-CloudTrail-CloudWatchLogs-Role",
    "--output", "json"
)

# SNS topic attributes only; do not collect subscriber endpoints
Save-AwsEvidence "15-sns-topic-attributes.json" @(
    "sns", "get-topic-attributes",
    "--topic-arn", "arn:aws:sns:ap-southeast-1:$($AccountId):Project06-BreakGlass-Alerts",
    "--query", "{TopicArn:Attributes.TopicArn,SubscriptionsConfirmed:Attributes.SubscriptionsConfirmed,SubscriptionsPending:Attributes.SubscriptionsPending,SubscriptionsDeleted:Attributes.SubscriptionsDeleted,DisplayName:Attributes.DisplayName}",
    "--output", "json"
)

# Terraform configuration validation and managed resource inventory
Push-Location $TerraformPath
try {
    $Validation = & terraform validate 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Terraform validation failed."
    }
    Save-TextEvidence "16-terraform-validate.txt" ($Validation | Out-String)

    $State = & terraform state list 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Terraform state listing failed."
    }
    Save-TextEvidence "17-terraform-state-list.txt" ($State | Out-String)

    $Plan = & terraform plan -input=false -no-color -detailed-exitcode 2>&1
    $PlanExitCode = $LASTEXITCODE

    Save-TextEvidence "18-terraform-final-plan.txt" ($Plan | Out-String)

    if ($PlanExitCode -eq 1) {
        throw "Terraform plan failed. Review 18-terraform-final-plan.txt."
    }

    if ($PlanExitCode -eq 2) {
        Write-Warning "Terraform detected changes. Review 18-terraform-final-plan.txt."
    }
    elseif ($PlanExitCode -eq 0) {
        Write-Host "Terraform drift check: No changes." -ForegroundColor Green
    }
}
finally {
    Pop-Location
}

$Manifest = Get-ChildItem -Path $RunPath -File |
    Sort-Object Name |
    ForEach-Object {
        "{0}  {1} bytes" -f $_.Name, $_.Length
    }

Save-TextEvidence "README.txt" (
    "Project 06 CLI evidence collection`r`n" +
    "Collection time: $(Get-Date -Format o)`r`n" +
    "Region: ap-southeast-1`r`n" +
    "Evidence files:`r`n" +
    ($Manifest -join "`r`n") +
    "`r`n`r`nNo raw CloudTrail event payloads or SNS subscriber endpoints are collected."
)

Write-Host "`nEvidence collection completed: $RunPath" -ForegroundColor Green