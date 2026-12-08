# AWS CLI Evidence

## 1. Purpose

This directory contains sanitized command-line evidence supporting the Project 07 Secrets Management architecture and its security controls.

Evidence is collected using AWS CLI v2 and PowerShell. The records demonstrate resource configuration, encryption settings, IAM permissions, rotation configuration, and audit activity.

## 2. Evidence Collection

Run the PowerShell collector from the portfolio repository root:

```powershell
.\07-Secrets-Management\scripts\collect-evidence.ps1 -Region "ap-southeast-1"
```

The collector creates a timestamped directory:

```text
evidence/cli/run-YYYYMMDD-HHMMSS/
```

Each collection includes:

| File | Evidence |
|---|---|
| `00-identity.json` | AWS caller identity |
| `01-secret-metadata.json` | Secrets Manager metadata and rotation configuration |
| `02-kms-key-metadata.json` | Customer-managed KMS key metadata |
| `03-kms-rotation-status.json` | KMS automatic rotation status |
| `04-kms-aliases.json` | KMS key alias |
| `05-kms-key-policy.json` | Default KMS key policy |
| `06-app-role.json` | Application IAM role and trust relationship |
| `07-app-role-policy-names.json` | Application inline policy names |
| `08-app-role-policy.json` | Application secret-read permissions |
| `09-rotation-role.json` | Rotation Lambda execution role |
| `10-rotation-role-policy-names.json` | Rotation role inline policy names |
| `11-rotation-role-policy.json` | Rotation permissions |
| `12-lambda-configuration.json` | Rotation Lambda configuration |
| `13-lambda-resource-policy.json` | Lambda invocation permission |
| `14-dynamodb-table.json` | Synthetic backend table configuration |
| `15-cloudtrail-secretsmanager-events.json` | Secrets Manager management-event summaries |
| `16-cloudwatch-log-group.json` | Lambda log-group configuration |
| `17-sanitized-rotation-log-events.json` | Filtered, approved rotation log messages |
| `README.txt` | Collection timestamp, region, and redaction notes |

## 3. Security and Redaction

The evidence collector:

- Does not call `GetSecretValue`.
- Does not retrieve or save secret payloads.
- Redacts 12-digit AWS account IDs.
- Redacts the configured IAM username.
- Saves only selected CloudTrail event fields.
- Filters CloudWatch log messages against an explicit allowlist.
- Does not modify AWS resources.

Review every collected file before publication. Do not commit passwords, access keys, tokens, private keys, secret values, or unnecessary personal information.

## 4. Validation Scope

The collected evidence supports inspection of:

1. Secrets Manager encryption and rotation configuration.
2. KMS key state, alias, key policy, and automatic rotation.
3. Application and rotation IAM trust relationships and permissions.
4. Lambda runtime, execution role, and invocation policy.
5. Synthetic DynamoDB backend configuration.
6. Secrets Manager management events recorded by CloudTrail.
7. CloudWatch log-group configuration.

A configuration record alone does not prove that a security control is enforced. Functional access and rotation tests must be considered separately.

## 5. Audit Interpretation

CloudTrail evidence may contain both successful and unsuccessful API activity from the configuration and testing process.

Historical failures should not be removed or represented as successful operations.

A `RotationSucceeded` event supports the recorded successful rotation. A filtered CloudWatch log file with zero matching messages is not proof of Lambda execution.

CloudTrail evidence collected here covers management events. It does not establish that Secrets Manager data events were configured.

## 6. Publication

Only reviewed, sanitized evidence should be committed to the portfolio repository.

The evidence demonstrates configuration and auditability while avoiding publication of secret material.