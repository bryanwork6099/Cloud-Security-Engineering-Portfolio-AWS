# Project 05 — CLI Evidence

## 1. Purpose

This directory contains command-line evidence for Project 05 — Secure Logging and Centralized Visibility.

The evidence demonstrates infrastructure preparation, AWS environment discovery, configuration validation, security control verification, and operational testing.

Evidence must represent commands that were actually executed and their genuine output.

Do not create fabricated command output or represent planned tests as completed.

---

## 2. Evidence Collection Principles

Follow these principles when collecting CLI evidence:

1. Capture the complete command and relevant output.
2. Include the date and time of the test.
3. Record the AWS account and region where relevant.
4. Verify the AWS identity before administrative operations.
5. Preserve error messages when they explain a blocked test.
6. Redact sensitive information before publishing.
7. Keep evidence files organized by test category.
8. Distinguish local validation from live AWS validation.

### Evidence Status

| Status | Meaning |
|---|---|
| PASS | Command executed and expected result verified |
| FAIL | Command executed but expected result was not achieved |
| BLOCKED | Test could not proceed because a prerequisite was unavailable |
| PENDING | Test has not been executed |

---

## 3. Directory Structure

Recommended evidence structure:

```text
evidence/
└── cli/
    ├── README.md
    ├── terraform-validation.txt
    ├── iam-json-validation.txt
    ├── aws-environment-discovery.txt
    ├── archive-validation.txt
    ├── iam-validation.txt
    ├── log-delivery-validation.txt
    ├── retention-validation.txt
    └── monitoring-validation.txt
```

Create each evidence file when the corresponding commands have actually been executed.

Do not create empty files merely to make the directory appear complete.

---

## 4. Local Terraform Validation Evidence

File:

```text
terraform-validation.txt
```

Capture the output from:

```powershell
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
```

Include:

- Terraform version.
- AWS provider version.
- Initialization result.
- Formatting result.
- Validation result.
- Date of validation.

These checks demonstrate local configuration validity, not successful AWS deployment.

Do not include Terraform state files or sensitive variable files.

---

## 5. IAM JSON Validation Evidence

File:

```text
iam-json-validation.txt
```

Capture the validation results for all Project 05 IAM JSON templates.

Include:

- Number of JSON files checked.
- JSON parsing result.
- UTF-8 encoding result.
- UTF-8 BOM check.
- Any validation errors.

Previously recorded local validation result:

```text
ValidJson all True
NoUtf8Bom all True
Total JSON files: 11
```

This is local syntax and encoding validation only.

It does not establish that AWS IAM accepts or successfully deploys every policy.

---

## 6. AWS Environment Discovery Evidence

File:

```text
aws-environment-discovery.txt
```

Capture relevant source-account discovery output.

Recommended commands:

### Identity

```powershell
aws sts get-caller-identity
```

### Organizations

```powershell
aws organizations describe-organization
aws organizations list-accounts
aws organizations list-aws-service-access-for-organization
```

### CloudTrail

```powershell
aws cloudtrail describe-trails `
    --include-shadow-trails `
    --region ap-southeast-1

aws cloudtrail list-event-data-stores `
    --region ap-southeast-1
```

### AWS Config

```powershell
aws configservice describe-configuration-recorders `
    --region ap-southeast-1

aws configservice describe-delivery-channels `
    --region ap-southeast-1

aws configservice describe-configuration-recorder-status `
    --region ap-southeast-1
```

### VPC Flow Logs

```powershell
aws ec2 describe-flow-logs `
    --region ap-southeast-1
```

These commands document the source-account baseline and existing resources.

Do not modify existing logging resources during evidence collection.

---

## 7. Archive Validation Evidence

File:

```text
archive-validation.txt
```

This file will be populated after the target archive account is activated and the archive infrastructure is deployed.

Recommended checks include:

- S3 bucket existence.
- Public Access Block configuration.
- Bucket ownership controls.
- Bucket policy.
- Bucket encryption.
- Versioning.
- Object Lock configuration.
- Object retention.

Example commands:

```powershell
aws s3api get-public-access-block `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1

aws s3api get-bucket-ownership-controls `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1

aws s3api get-bucket-versioning `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1

aws s3api get-object-lock-configuration `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1

aws s3api get-bucket-encryption `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Replace placeholders only after the actual resource identifiers are available.

---

## 8. IAM Validation Evidence

File:

```text
iam-validation.txt
```

After role deployment, collect evidence for:

- Source deployment operator role.
- Archive deployment role.
- Archive reader role.
- Config recorder role.
- Trust policies.
- Attached and inline permissions.
- Cross-account role assumption.
- Resulting AWS identities.
- Unauthorized operation denials.

Recommended commands:

```powershell
aws sts get-caller-identity

aws iam get-role `
    --role-name "<ROLE-NAME>"

aws iam list-attached-role-policies `
    --role-name "<ROLE-NAME>"

aws iam list-role-policies `
    --role-name "<ROLE-NAME>"
```

For cross-account operations, record the assumed role identity using:

```powershell
aws sts get-caller-identity
```

Never publish ExternalId values, access keys, secret keys, or session tokens.

---

## 9. Log Delivery Evidence

File:

```text
log-delivery-validation.txt
```

After deployment, capture:

### CloudTrail

```powershell
aws cloudtrail describe-trails `
    --include-shadow-trails `
    --region ap-southeast-1
```

```powershell
aws cloudtrail get-trail-status `
    --name "<TRAIL-NAME>" `
    --region ap-southeast-1
```

### AWS Config

```powershell
aws configservice describe-configuration-recorder-status `
    --region ap-southeast-1
```

### VPC Flow Logs

```powershell
aws ec2 describe-flow-logs `
    --region ap-southeast-1
```

Record delivery status, errors, and evidence that expected log objects arrived.

Do not claim successful delivery based solely on a resource existing.

---

## 10. Retention and Integrity Evidence

File:

```text
retention-validation.txt
```

Capture:

- Versioning status.
- Object Lock configuration.
- Default retention.
- Test object retention.
- KMS encryption configuration.
- KMS rotation status.
- CloudTrail log file validation configuration.
- CloudTrail digest validation output.

Example:

```powershell
aws cloudtrail validate-logs `
    --trail-arn "<CLOUDTRAIL-TRAIL-ARN>" `
    --start-time "<START-TIME>" `
    --end-time "<END-TIME>" `
    --region ap-southeast-1
```

Use a controlled test object for deletion and retention tests.

Never perform destructive tests against actual security evidence.

---

## 11. Monitoring Evidence

File:

```text
monitoring-validation.txt
```

After deployment, collect:

- CloudWatch metric filters.
- CloudWatch metrics.
- Alarm configuration.
- Alarm state.
- SNS topic configuration.
- SNS subscription confirmation.
- Controlled event detection results.
- Notification delivery results.

Recommended commands:

```powershell
aws cloudwatch describe-alarms `
    --region ap-southeast-1

aws logs describe-metric-filters `
    --region ap-southeast-1

aws sns list-topics `
    --region ap-southeast-1

aws sns list-subscriptions `
    --region ap-southeast-1
```

Record actual alarm transitions and notification results.

---

## 12. Evidence Formatting

For each test, use a consistent format:

```text
Project: 05 - Centralized Logging
Test: <TEST NAME>
Date: <DATE AND TIME>
Account: <ACCOUNT ID>
Region: ap-southeast-1
Status: PASS / FAIL / BLOCKED / PENDING

Command:
<COMMAND EXECUTED>

Output:
<ACTUAL COMMAND OUTPUT>

Result:
<WHAT WAS VERIFIED>

Notes:
<ERROR, LIMITATION, OR FOLLOW-UP ACTION>
```

Use timestamps with the appropriate timezone.

Do not alter command output in a way that changes its meaning.

Redact sensitive values while preserving the information needed to understand the result.

---

## 13. Sensitive Information Handling

Before committing evidence to GitHub, inspect all files for:

- AWS access keys.
- Secret access keys.
- Session tokens.
- Passwords.
- ExternalId values.
- Private keys.
- Certificates containing private material.
- Sensitive account configuration.
- Confidential security log contents.

Never publish credentials or secrets.

Account IDs, resource identifiers, and public architecture details should still be reviewed before publication.

The `.gitignore` file must remain configured to exclude credential files, sensitive local configuration, private keys, and Terraform state.

---

## 14. Current Evidence Status

| Evidence category | Status |
|---|---|
| Terraform validation | Available |
| IAM JSON validation | Available |
| Source environment discovery | Available |
| Archive validation | BLOCKED |
| IAM deployment validation | BLOCKED |
| Cross-account validation | BLOCKED |
| Log delivery validation | BLOCKED |
| Retention validation | BLOCKED |
| CloudTrail integrity validation | BLOCKED |
| Monitoring validation | BLOCKED |

The blocked tests depend on target-account service activation and subsequent infrastructure deployment.

---

## 15. Completion Criteria

CLI evidence collection will be considered complete when:

- All executed tests have recorded outputs.
- Each result has a clear status.
- Successful deployment checks are supported by actual AWS CLI output.
- Security tests include expected and actual results.
- Blocked tests have documented reasons.
- Sensitive information has been redacted.
- Evidence files are reviewed before GitHub publication.
- No credentials or Terraform state are included in the repository.

**Current status:** Local validation and source-account discovery evidence are available. Deployment-dependent CLI evidence remains pending.