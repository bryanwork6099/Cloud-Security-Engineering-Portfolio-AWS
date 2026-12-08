# AWS Secrets Management Screenshots

## 1. Purpose

This directory contains visual evidence of the AWS Secrets Management architecture and its security configurations.

Screenshots complement AWS CLI evidence by illustrating relevant AWS Management Console settings, resource relationships, encryption configuration, access controls, and operational monitoring.

## 2. Recommended Screenshot Inventory

| Screenshot | Console Area | Evidence |
|---|---|---|
| `01-secrets-manager-overview.png` | AWS Secrets Manager | Project 07 secret metadata |
| `02-secret-encryption.png` | AWS Secrets Manager / KMS | Customer-managed encryption key configuration |
| `03-kms-key-policy.png` | AWS KMS | Key policy and authorized principals |
| `04-application-iam-role.png` | AWS IAM | Application role and restricted permissions |
| `05-rotation-iam-role.png` | AWS IAM | Dedicated rotation execution role |
| `06-rotation-lambda.png` | AWS Lambda | Rotation function configuration |
| `07-rotation-configuration.png` | AWS Secrets Manager | Rotation configuration |
| `08-dynamodb-backend.png` | Amazon DynamoDB | Synthetic backend table |
| `09-cloudtrail-audit.png` | AWS CloudTrail | Secrets Manager management-event records |
| `10-cloudwatch-monitoring.png` | Amazon CloudWatch | Rotation logs, metrics, and alarms |

## 3. Screenshot Guidelines

- Capture the relevant AWS console configuration clearly.
- Include resource names where appropriate.
- Avoid displaying secret values or sensitive credentials.
- Do not expose access keys, session tokens, passwords, or private keys.
- Avoid screenshots of secret-value retrieval pages.
- Redact unnecessary account identifiers and sensitive information before publication.
- Use consistent filenames and numbering.

## 4. Evidence Quality

Each screenshot should demonstrate a specific configuration or security control.

Screenshots should be readable, relevant, and consistent with the corresponding CLI evidence.

A screenshot of a configuration page alone does not prove that the associated security behavior works. Access restrictions, rotation behavior, and audit visibility should also be validated through appropriate tests and CLI evidence.

## 5. Publication

Review every screenshot before committing it to GitHub.

Do not publish screenshots containing:

- Actual secret values.
- AWS credentials or authentication tokens.
- Private keys or certificates.
- Sensitive environment variables.
- Unredacted confidential infrastructure information.

Screenshots are supporting evidence and should be accompanied by the relevant technical documentation and CLI records.