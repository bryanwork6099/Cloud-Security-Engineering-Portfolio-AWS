# Operational Runbook — Cloud Security Audit

## 1. Purpose

This runbook documents how to prepare, execute, validate, and review an AWS security assessment using Prowler.

The procedures use PowerShell, AWS CLI, Docker, and a dedicated read-only IAM role.

The commands are designed for manual execution with verification checkpoints.

## 2. Prerequisites

Required tools:

- Windows 11
- PowerShell
- AWS CLI
- Docker Desktop
- Prowler Docker image
- AWS CLI profile named `prowler-audit`

The operator must have permission to assume the dedicated audit role.

## 3. Configure Assessment Variables

Open PowerShell from the portfolio root directory.

```powershell
$ProjectPath = Join-Path (Get-Location).Path "04-Cloud-Security-Audit"
$Profile = "prowler-audit"
$Region = "ap-southeast-1"

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ReportPath = Join-Path $ProjectPath "reports\audit-$timestamp"

New-Item -ItemType Directory -Path $ReportPath -Force | Out-Null
```

Verify the project directory:

```powershell
Test-Path $ProjectPath
```

Expected result:

`True`

## 4. Verify AWS Identity

Confirm the active assumed role before running the assessment.

```powershell
aws sts get-caller-identity --profile $Profile
```

Verify that the returned identity belongs to the dedicated audit role.

Do not proceed if the active identity is unexpected.

## 5. Verify Docker

Check Docker availability:

```powershell
docker version
```

Check the Prowler image:

```powershell
docker run --rm prowlercloud/prowler:stable --version
```

The assessment used Prowler version 5.53.0.

For reproducible future assessments, record the exact image version or digest rather than relying indefinitely on the mutable `stable` tag.

## 6. Prepare Docker Mounts

Mount the local AWS configuration directory read-only.

```powershell
$awsConfigPath = Join-Path $env:USERPROFILE ".aws"

$awsMount = "type=bind,source=$awsConfigPath,target=/home/prowler/.aws,readonly"

$reportMount = "type=bind,source=$ReportPath,target=/output"
```

Verify that the source directories exist:

```powershell
Test-Path $awsConfigPath
Test-Path $ReportPath
```

Both should return `True`.

## 7. Verify Container AWS Identity

Confirm that the container can assume the expected audit role.

```powershell
docker run --rm `
    --mount "$awsMount" `
    --entrypoint /home/prowler/.venv/bin/python `
    prowlercloud/prowler:stable `
    -c "import boto3; s=boto3.Session(profile_name='prowler-audit'); print(s.client('sts').get_caller_identity())"
```

Verify that the returned identity is the expected assumed role.

Do not proceed if role assumption fails.

## 8. Execute Prowler Assessment

Run the assessment:

```powershell
docker run --rm `
    --mount "$awsMount" `
    --mount "$reportMount" `
    prowlercloud/prowler:stable `
    aws `
    --profile $Profile `
    --region $Region `
    --output-directory /output `
    --output-formats csv html json-ocsf
```

The assessment may take several minutes depending on the number of services and resources.

### Important Execution Note

A non-zero Docker exit code was observed during the initial assessment even though Prowler reported completion and generated report files.

Do not treat report generation alone as proof of a clean process exit.

For future runs, inspect:

- Prowler completion output.
- Docker exit code.
- Report file existence.
- CSV record counts.
- Any scanner errors or permission failures.

Do not automatically rerun a lengthy assessment solely because the process exit code is non-zero. Investigate the error first.

## 9. Verify Report Generation

List generated files:

```powershell
Get-ChildItem $ReportPath -File |
    Select-Object Name, Length, LastWriteTime |
    Format-Table -AutoSize
```

Confirm that the expected report formats were generated:

- CSV
- HTML
- OCSF JSON

Do not publish raw reports without reviewing their contents for sensitive information.

## 10. Analyze CSV Results

Identify the main CSV report:

```powershell
$sourceReport = Get-ChildItem $ReportPath -Filter "*.csv" |
    Where-Object { $_.Name -notmatch "compliance" } |
    Select-Object -First 1
```

Import the report using its semicolon delimiter:

```powershell
$csv = Import-Csv -Path $sourceReport.FullName -Delimiter ';'
```

Summarize assessment statuses:

```powershell
$csv |
    Group-Object STATUS |
    Select-Object Name, Count |
    Format-Table -AutoSize
```

Summarize failed findings by severity:

```powershell
$csv |
    Where-Object { $_.STATUS -eq "FAIL" } |
    Group-Object SEVERITY |
    Select-Object Name, Count |
    Format-Table -AutoSize
```

Group failed checks:

```powershell
$csv |
    Where-Object { $_.STATUS -eq "FAIL" } |
    Group-Object SERVICE_NAME, CHECK_ID, CHECK_TITLE, SEVERITY |
    Sort-Object Count -Descending |
    Select-Object Count, Name |
    Format-Table -AutoSize
```

## 11. Independent AWS CLI Validation

Use the dedicated audit profile for read-only validation.

Examples:

### EBS Default Encryption

```powershell
aws ec2 get-ebs-encryption-by-default `
    --region $Region `
    --profile $Profile
```

### GuardDuty

```powershell
aws guardduty list-detectors `
    --region $Region `
    --profile $Profile
```

### CloudTrail

```powershell
aws cloudtrail describe-trails `
    --no-include-shadow-trails `
    --region $Region `
    --profile $Profile
```

### EC2 Metadata Defaults

```powershell
aws ec2 get-instance-metadata-defaults `
    --region $Region `
    --profile $Profile
```

### Existing EC2 Instance Metadata Settings

```powershell
aws ec2 describe-instances `
    --region $Region `
    --profile $Profile `
    --query "Reservations[].Instances[].{State:State.Name,IMDSv2:MetadataOptions.HttpTokens,MetadataEndpoint:MetadataOptions.HttpEndpoint}" `
    --output table
```

Use these commands to verify current configuration, not to modify it.

## 12. Security and Operational Restrictions

During a read-only assessment:

- Do not use Prowler fixer options.
- Do not enable external report uploads.
- Do not enable services solely to make findings pass.
- Do not change IAM permissions without identifying the exact missing permission and its justification.
- Do not inspect or use other IAM users' access keys or credentials.
- Do not expose raw findings publicly.
- Do not commit AWS credentials, secrets, or private configuration files.

## 13. Report Retention

Keep raw reports in the local project reports directory.

The reports directory is excluded from Git.

Publish only sanitized aggregate evidence after checking that it contains no account identifiers, resource identifiers, ARNs, IAM usernames, IP addresses, or credentials.

## 14. Troubleshooting

| Problem | Investigation |
|---|---|
| AWS role assumption fails | Verify the active CLI profile, role trust policy, and operator authorization. |
| Docker cannot access AWS configuration | Verify the mount path and read-only mount configuration. |
| Prowler cannot authenticate | Verify the container can assume the expected role using STS. |
| Access denied during assessment | Identify the specific denied API action before considering any permission changes. |
| No report files generated | Review the complete scanner output and Docker exit status. |
| Docker exits non-zero after scan completion | Inspect the process error and validate generated report completeness before rerunning. |
| CSV import produces incorrect columns | Import using the semicolon delimiter. |

## 15. Completion Criteria

An assessment run is considered ready for documentation when:

- AWS identity is verified.
- The expected audit role is assumed.
- Prowler reports completion.
- Expected report files are present.
- CSV records can be imported and summarized.
- Selected findings have independent validation where practical.
- Public evidence has been sanitized.
- No remediation was performed without explicit authorization.