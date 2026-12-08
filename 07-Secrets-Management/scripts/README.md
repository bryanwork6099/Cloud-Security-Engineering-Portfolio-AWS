# Project 07 Automation Scripts

## 1. Purpose

This directory contains PowerShell scripts for inspecting, validating, and collecting evidence from the AWS Secrets Management environment.

The scripts use the AWS CLI and are designed to support repeatable security verification without exposing secret values.

## 2. Script Organization

```text
scripts/
├── README.md
├── verify-identity.ps1
├── verify-secrets-manager.ps1
├── verify-kms.ps1
├── verify-iam.ps1
├── verify-rotation.ps1
├── verify-cloudtrail.ps1
└── collect-evidence.ps1
```

## 3. Script Responsibilities

| Script | Responsibility |
|---|---|
| `verify-identity.ps1` | Verify the AWS caller identity, account, and region |
| `verify-secrets-manager.ps1` | Inspect secret metadata, encryption, and rotation configuration |
| `verify-kms.ps1` | Inspect the customer-managed key, alias, and key policy |
| `verify-iam.ps1` | Review application and rotation role configurations |
| `verify-rotation.ps1` | Inspect rotation Lambda and Secrets Manager rotation settings |
| `verify-cloudtrail.ps1` | Inspect CloudTrail configuration and relevant audit events |
| `collect-evidence.ps1` | Collect approved configuration output into the CLI evidence directory |

## 4. Execution Requirements

- Windows PowerShell or PowerShell 7.
- AWS CLI v2.
- An authorized AWS identity.
- Appropriate read-only permissions for inspection scripts.
- AWS region: `ap-southeast-1`.

Run scripts from the Project 07 directory or use explicitly resolved paths to avoid writing evidence to an unintended location.

## 5. Security Requirements

All scripts must follow these principles:

- Never retrieve secret values for evidence collection.
- Never print credentials, passwords, tokens, or access keys.
- Never write secret values to files.
- Avoid unrestricted IAM or resource-policy changes.
- Do not modify resources belonging to other portfolio projects.
- Use explicit resource identifiers and region settings.
- Check AWS CLI exit codes and report failures clearly.
- Use least-privilege permissions.
- Preserve existing files when collecting evidence.

## 6. Validation Principles

Scripts should distinguish between:

- Resource exists.
- Resource configuration is correct.
- Security control is enforced.
- Functional behavior has been tested.

A successful metadata query does not establish that access restrictions or rotation behavior are functioning correctly.

## 7. Evidence Handling

Collected output should be stored under:

```text
evidence/cli/
```

Use JSON output for structured AWS resource metadata where practical.

Review all collected files before publishing them. Remove credentials, secret values, tokens, and unnecessary sensitive account information.

## 8. Operational Safety

Project 07 uses dedicated resources and an isolated synthetic backend.

Automation scripts must not alter the existing RDS database, its managed secret, or resources belonging to Projects 01–06.

Any operation that changes AWS resources should be explicitly identified, reviewed, and executed separately from read-only verification.