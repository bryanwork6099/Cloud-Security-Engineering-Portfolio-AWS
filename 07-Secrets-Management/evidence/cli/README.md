# AWS CLI Evidence

## 1. Purpose

This directory contains command-line evidence supporting the Secrets Management architecture and its security controls.

Evidence is collected using the AWS CLI and PowerShell to provide reproducible records of AWS resource configuration, access permissions, encryption settings, rotation configuration, and audit activity.

## 2. Evidence Categories

| Category | Evidence |
|---|---|
| AWS identity | AWS account, caller identity, and configured region |
| Secrets Manager | Secret metadata, encryption configuration, and rotation settings |
| AWS KMS | Customer-managed key metadata, alias, key state, and policy |
| IAM | Application and rotation role policies and trust relationships |
| AWS Lambda | Rotation function configuration, runtime, and execution role |
| Amazon DynamoDB | Synthetic backend table configuration |
| CloudTrail | Secrets Manager management-event records |
| CloudWatch | Rotation function logs, metrics, and alarms |

## 3. Recommended Evidence Files

Organize collected evidence using descriptive filenames:

```text
evidence/cli/
├── README.md
├── identity/
├── secrets-manager/
├── kms/
├── iam/
├── lambda/
├── dynamodb/
├── cloudtrail/
└── cloudwatch/
```

Use timestamps in filenames when multiple records are collected for the same resource.

Example:

```text
secrets-manager/
├── secret-metadata.json
├── rotation-configuration.json
└── resource-policy.json
```

## 4. Evidence Collection Guidelines

- Use the AWS CLI with the intended AWS account and `ap-southeast-1` region.
- Verify the caller identity before collecting evidence.
- Prefer metadata and configuration queries over commands that return secret values.
- Do not use `get-secret-value` to collect evidence.
- Do not include credentials, access keys, session tokens, or secret values in captured output.
- Preserve the original command output where practical.
- Record the collection date and relevant AWS resource identifier.
- Redact account-specific or sensitive information when publishing evidence publicly.

## 5. Security Validation

CLI evidence should support verification of the following controls:

1. The application role can access only its designated secret.
2. Unauthorized identities cannot retrieve the secret.
3. The secret uses the dedicated customer-managed KMS key.
4. The KMS key policy restricts cryptographic operations to authorized principals.
5. The rotation Lambda uses its dedicated execution role.
6. Rotation configuration references the intended secret and function.
7. The synthetic backend is isolated from existing portfolio databases.
8. CloudTrail records relevant Secrets Manager management events.
9. CloudWatch provides operational visibility into rotation execution.

## 6. Audit and Publication

Evidence should be reviewed before being committed to GitHub.

Remove or redact:

- Secret values and previous secret versions.
- AWS access keys and session credentials.
- Authentication tokens and passwords.
- Private keys and certificates.
- Sensitive environment variables.
- Unnecessary personal or account information.

CLI evidence demonstrates resource configuration and auditability. It should not be treated as proof of a security control unless the relevant access or behavior has also been validated.