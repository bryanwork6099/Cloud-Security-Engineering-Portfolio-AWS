# Project 07 Automation Scripts

## 1. Purpose

This directory contains PowerShell automation for collecting configuration and audit evidence from the AWS Secrets Management environment.

The scripts use AWS CLI v2 and are designed to provide repeatable, read-only security verification without retrieving or exposing secret values.

## 2. Available Scripts

| Script | Responsibility |
|---|---|
| `collect-evidence.ps1` | Collect sanitized AWS resource metadata, IAM configuration, KMS settings, Lambda configuration, DynamoDB metadata, CloudTrail events, and CloudWatch log-group configuration |

## 3. Evidence Collection

Run the collector from the portfolio repository root:

```powershell
.\07-Secrets-Management\scripts\collect-evidence.ps1 -Region "ap-southeast-1"
```

The collector creates a timestamped directory under:

```text
evidence/cli/run-YYYYMMDD-HHMMSS/
```

The collected records include:

- AWS caller identity
- Secrets Manager metadata and rotation configuration
- KMS key metadata, aliases, rotation status, and default key policy
- Application and rotation IAM roles and inline policies
- Lambda configuration and resource-based permission
- Synthetic DynamoDB backend configuration
- Secrets Manager CloudTrail management events
- Lambda CloudWatch log-group configuration

The collector also redacts AWS account IDs and the configured IAM username from saved output.

## 4. Execution Requirements

- Windows PowerShell or PowerShell 7
- AWS CLI v2
- An authorized AWS identity
- Read permissions for the resources being inspected
- AWS region `ap-southeast-1`

The caller identity should be verified before collecting evidence.

## 5. Security Requirements

The collector follows these principles:

- Never calls `secretsmanager get-secret-value`
- Never writes secret values to files
- Does not retrieve application passwords or credential payloads
- Does not modify AWS resources
- Uses explicit resource identifiers and region settings
- Captures AWS CLI errors separately for review
- Redacts account IDs and the configured IAM username before publication

Collected evidence must still be reviewed before being committed to GitHub.

## 6. Operational Safety

Project 07 uses dedicated resources and an isolated synthetic credential backend.

The collector does not modify the existing RDS database, its managed secret, or resources belonging to Projects 01–06.

Evidence collection is separate from resource deployment, secret rotation, and IAM policy changes.