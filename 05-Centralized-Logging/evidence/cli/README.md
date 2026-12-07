# Project 05 — CLI Evidence

## 1. Purpose

This directory contains command-line evidence for Project 05 — Secure Logging and Centralized Visibility.

The evidence records local infrastructure configuration validation, IAM JSON validation, AWS Organizations discovery, source-account environment discovery, and existing logging resources.

All evidence must represent commands that were actually executed and their genuine output. Do not fabricate command output or represent proposed architecture, planned tests, or unexecuted operations as completed.

## 2. Evidence Collection Principles

Follow these principles when collecting CLI evidence:

1. Capture the command and relevant output.
2. Include the date and time of the test.
3. Record the AWS account and region where relevant.
4. Verify the AWS identity before administrative operations.
5. Preserve error messages and command exit codes.
6. Redact sensitive information before publication.
7. Organize evidence by capture date and test category.
8. Distinguish local configuration validation from live AWS validation.
9. Do not modify existing AWS resources during read-only evidence collection.
10. Keep unrelated infrastructure and logging resources outside this project's evidence.

### Test result definitions

| Result | Meaning |
|---|---|
| PASS | The command executed and the expected result was verified |
| FAIL | The command executed but the expected result was not achieved |
| BLOCKED | A test was attempted but could not proceed because a prerequisite or permission was unavailable |
| NOT RUN | The test has not been executed |

A successful command exit code does not automatically mean the underlying security control has passed. Interpret the actual output against the test objective.

## 3. Directory Structure

Evidence is organized into timestamped capture directories.

```text
evidence/
└── cli/
    ├── README.md
    └── run-20261207-150931/
        ├── terraform-validation.txt
        ├── iam-json-validation.txt
        ├── aws-environment-discovery.txt
        └── source-project05-resource-inventory.txt
```

Additional evidence files should be added only after their corresponding commands have actually been executed.

Do not create empty files merely to make the directory appear complete.

Do not include unrelated CloudTrail trail discovery output in the published Project 05 evidence.

## 4. Local Terraform Validation

Evidence file:

```text
run-20261207-150931/terraform-validation.txt
```

The captured validation includes:

- Terraform version: `1.17.2`
- AWS provider: `hashicorp/aws v5.100.0`
- Terraform formatting check
- Terraform configuration validation

Captured results:

- `terraform fmt -check -recursive`: exit code `0`
- `terraform validate`: exit code `0`
- Terraform reported: `Success! The configuration is valid.`

These results establish successful local formatting and configuration validation.

They do not establish successful AWS deployment, provider API acceptance, resource creation, service integration, or runtime behavior.

The captured evidence does not include a Terraform initialization result. If initialization is performed as a separate validation step, capture its actual output in a subsequent evidence record.

Recommended commands:

```powershell
terraform -chdir=terraform version
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
```

For an offline backend-independent initialization check, use:

```powershell
terraform -chdir=terraform init -backend=false
```

Do not include Terraform state files, sensitive variable files, or credentials in published evidence.

## 5. IAM JSON Validation

Evidence file:

```text
run-20261207-150931/iam-json-validation.txt
```

The captured local validation covers the Project 05 IAM policy and trust JSON files.

Recorded results:

| Check | Result |
|---|---:|
| Total JSON files | 10 |
| Valid JSON files | 10 |
| Files without UTF-8 BOM | 10 |
| JSON parsing errors | 0 |

All 10 files passed JSON syntax validation and were checked for the absence of a UTF-8 BOM.

This is local syntax and encoding validation only. It does not establish that AWS IAM accepts the policies, that the trust relationships work, or that role assumption and permissions behave as intended.

## 6. AWS Environment Discovery

Evidence file:

```text
run-20261207-150931/aws-environment-discovery.txt
```

The source-account discovery records the AWS identity, default region, Organizations information, CloudTrail inventory in the project region, AWS Config resources, and existing VPC Flow Logs.

### Verified AWS identity

```text
Account: <SOURCE_ACCOUNT_ID>
IAM identity: <DEPLOYMENT_IAM_USERNAME>
Default region: ap-southeast-1
```

### AWS Organizations

The captured output identifies:

- Organization ID: `<ORGANIZATION_ID>`
- Feature set: `ALL`
- Source account: `<SOURCE_ACCOUNT_ID>`
- Target account: `<ARCHIVE_ACCOUNT_ID>`
- Both accounts were reported as `ACTIVE`.

The Organizations service-access query returned no enabled service principals.

### CloudTrail

The CloudTrail inventory query in `ap-southeast-1` returned an empty trail list.

The CloudTrail Lake event data store query in `ap-southeast-1` also returned an empty list.

These results describe the queried project region only. They do not establish that CloudTrail resources are absent from every AWS region.

Project 05 must use its own dedicated organization-wide CloudTrail architecture. Unrelated existing CloudTrail trails must not be used, modified, or incorporated into this project's implementation or evidence.

### AWS Config

The following queries returned empty results in `ap-southeast-1`:

- Configuration recorders
- Delivery channels
- Configuration recorder status

These results establish the observed source-account baseline at the time of capture.

### Existing VPC Flow Logs

Two existing VPC Flow Logs were returned:

| Flow Log ID | Destination type | Flow Log status | Delivery status |
|---|---|---|---|
| `<EXISTING_FLOW_LOG_S3>` | S3 | ACTIVE | SUCCESS |
| `<EXISTING_FLOW_LOG_CLOUDWATCH>` | CloudWatch Logs | ACTIVE | SUCCESS |

Both records refer to an existing VPC.

These are pre-existing environment resources. Project 05 evidence must not imply that this project created or modified them.

Preserve their existing destinations when implementing any additional Flow Logs integration.

## 7. Project 05 Source Resource Inventory

Evidence file:

```text
run-20261207-150931/source-project05-resource-inventory.txt
```

The source-account inventory queried the expected Project 05 resource names.

Captured results:

| Resource lookup | Observed result |
|---|---|
| Project 05 archive and Config staging bucket name matches | No matches returned |
| Expected Config staging bucket | `404 Not Found` |
| `Project05-*` IAM roles | No matches returned |
| Project 05 / centralized KMS aliases in `ap-southeast-1` | No matches returned |

The Config staging bucket lookup returned exit code `254`. This is a failed resource lookup, not a successful bucket validation.

The inventory is limited to the source account and the specified names and region. It does not establish the state of the target archive account.

## 8. Archive Validation

Recommended evidence filename:

```text
archive-validation.txt
```

Run archive validation only after the actual archive bucket has been provisioned and its account and region have been confirmed.

Recommended checks include:

- S3 bucket existence
- Public Access Block configuration
- Bucket ownership controls
- Bucket policy
- Bucket encryption
- Versioning
- Object Lock configuration
- Default retention configuration
- Test object retention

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

Use actual resource identifiers only after verifying them. Do not treat a successful bucket lookup as proof that all archive security controls are configured correctly.

## 9. IAM Deployment and Cross-Account Validation

Recommended evidence filename:

```text
iam-validation.txt
```

After the relevant roles have been deployed, collect evidence for:

- Source deployment operator role
- Source security reader role
- Archive deployment role
- Archive reader role
- Config recorder role
- S3 replication role
- Trust policies
- Attached and inline permissions
- Cross-account role assumption
- Resulting AWS identities
- Expected unauthorized operation denials

Recommended commands:

```powershell
aws iam get-role `
    --role-name "<ROLE-NAME>"

aws iam list-attached-role-policies `
    --role-name "<ROLE-NAME>"

aws iam list-role-policies `
    --role-name "<ROLE-NAME>"
```

For cross-account role assumption, record the resulting identity:

```powershell
aws sts get-caller-identity
```

Never publish ExternalId values, access keys, secret keys, session tokens, or other credentials.

## 10. Log Delivery Validation

Recommended evidence filename:

```text
log-delivery-validation.txt
```

After deployment, capture actual service configuration and delivery results.

### CloudTrail

```powershell
aws cloudtrail describe-trails `
    --region ap-southeast-1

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

For each service, record:

- Actual resource configuration
- Delivery status
- Delivery errors
- Evidence that expected log objects arrived in the intended destination
- Relevant timestamps

Do not claim successful delivery based solely on the existence of a resource.

The Project 05 Config architecture uses a source staging bucket and cross-account replication to the archive destination. Validate both the source delivery and the replication result.

## 11. Retention and Integrity Validation

Recommended evidence filename:

```text
retention-validation.txt
```

Capture:

- Bucket versioning status
- Object Lock configuration
- Default retention configuration
- Test object retention
- KMS encryption configuration
- KMS key rotation status
- CloudTrail log file validation configuration
- CloudTrail digest validation output

Example CloudTrail integrity validation:

```powershell
aws cloudtrail validate-logs `
    --trail-arn "<CLOUDTRAIL-TRAIL-ARN>" `
    --start-time "<START-TIME>" `
    --end-time "<END-TIME>" `
    --region ap-southeast-1
```

Use controlled test objects for retention and deletion tests. Never perform destructive tests against actual security evidence.

For Object Lock, document the configured retention mode and period. Governance mode must not be described as equivalent to Compliance mode.

## 12. Monitoring Validation

Recommended evidence filename:

```text
monitoring-validation.txt
```

After monitoring resources have been deployed, collect:

- CloudWatch metric filters
- CloudWatch metrics
- Alarm configuration
- Alarm state
- SNS topic configuration
- SNS subscription confirmation
- Controlled event detection results
- Notification delivery results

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

Record actual alarm transitions and notification results. A configured alarm does not by itself prove that an event was detected or a notification was delivered.

## 13. Evidence Record Format

Use a consistent structure for each test:

```text
Project: 05 - Centralized Logging
Test: <TEST NAME>
Date: <DATE AND TIME WITH TIMEZONE>
Account: <ACCOUNT ID>
Region: <AWS REGION>
Status: PASS / FAIL / BLOCKED / NOT RUN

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

Preserve command output and exit codes. Redact sensitive values without changing the meaning of the results.

## 14. Sensitive Information Handling

Before committing evidence to GitHub, inspect all files for:

- AWS access keys
- Secret access keys
- Session tokens
- Passwords
- ExternalId values
- Private keys
- Certificates containing private material
- Sensitive account configuration
- Confidential security log contents

Never publish credentials or secrets.

Account IDs, resource identifiers, ARNs, account names, and architecture details must be reviewed before publication.

The `.gitignore` file must exclude credential files, sensitive local configuration, private keys, and Terraform state.

Do not include unrelated CloudTrail trails, their destinations, or unrelated account resources in Project 05's published evidence.

## 15. Evidence Review

Before publishing:

1. Confirm every evidence file corresponds to a command that was actually executed.
2. Check command exit codes and output.
3. Distinguish successful local validation from live AWS validation.
4. Ensure empty results and failed lookups are accurately described.
5. Verify that existing VPC Flow Logs are not represented as newly created.
6. Exclude unrelated CloudTrail trail information.
7. Review account and resource identifiers for disclosure.
8. Confirm no credentials, secrets, or Terraform state are included.
9. Run `git diff --check` before staging the evidence.

The evidence set should provide a reproducible record of the commands executed and the environment observed, without implying that unexecuted deployment or runtime tests succeeded.