# Project 07 — Secrets Management and Credential Hygiene

## Overview

This project demonstrates secure application secrets management using AWS-native services, encryption, identity controls, and automation.

It implements centralized credential storage with AWS Secrets Manager, customer-managed encryption through AWS KMS, least-privilege access using IAM, runtime secret retrieval with Python and Boto3, and automated credential rotation using AWS Lambda.

The solution also incorporates CloudTrail auditing and CloudWatch monitoring to improve security visibility and operational accountability.

## Objectives

- Centralize application secrets using AWS Secrets Manager.
- Encrypt secrets using a dedicated customer-managed KMS key.
- Enforce least-privilege access for application and automation identities.
- Retrieve credentials securely at runtime using Boto3.
- Implement automated secret rotation and version management.
- Audit secrets management operations through CloudTrail.
- Monitor rotation execution and failures through CloudWatch.
- Demonstrate secure credential migration and incident response procedures.

## Architecture

| AWS Service | Purpose |
|---|---|
| AWS Secrets Manager | Centralized secret storage and rotation |
| AWS KMS | Customer-managed encryption |
| AWS IAM | Least-privilege access control |
| AWS Lambda | Automated credential rotation |
| Amazon DynamoDB | Isolated synthetic credential backend |
| AWS CloudTrail | API activity auditing |
| Amazon CloudWatch | Logging and operational monitoring |

## Repository Structure

```text
07-Secrets-Management/
├── README.md
├── architecture/
│   └── architecture.md
├── examples/
│   ├── insecure/
│   │   └── hardcoded-creds.py
│   └── secure/
│       ├── secrets-manager-client.py
│       └── rotation-lambda.py
├── terraform/
│   ├── main.tf
│   ├── secrets.tf
│   ├── rotation.tf
│   ├── iam.tf
│   ├── kms.tf
│   └── variables.tf
├── scripts/
├── docs/
│   ├── migration-guide.md
│   ├── rotation-setup.md
│   └── incident-response.md
└── evidence/
    ├── cli/
    └── screenshots/
```

## Security Features

### Centralized Secrets Management
Application credentials are stored in AWS Secrets Manager instead of being embedded in source code or unmanaged configuration files.

### Encryption at Rest
A dedicated customer-managed KMS key protects the Project 07 secret.

### Least-Privilege IAM
Separate application and rotation identities restrict access to the resources and API operations required by each workload.

### Runtime Secret Retrieval
Python applications retrieve credentials dynamically through Boto3 without embedding secret values in application code.

### Automated Rotation
AWS Lambda implements the Secrets Manager four-step rotation lifecycle:

1. Create a pending secret version.
2. Update the synthetic credential backend.
3. Validate the new credential.
4. Promote the validated version to the current version.

### Audit and Monitoring
CloudTrail records Secrets Manager management activity, while CloudWatch provides operational visibility into rotation execution and failures.

## Credential Security Principles

- Never hardcode passwords, API keys, or access keys.
- Never commit real credentials or secret values to Git.
- Avoid sharing environment files containing sensitive values.
- Use IAM roles instead of long-lived access keys where supported.
- Restrict secret access to authorized workloads.
- Rotate credentials through controlled automation.
- Prevent sensitive values from appearing in application and Lambda logs.

## Technology Stack

- Amazon Web Services
- AWS Secrets Manager
- AWS Key Management Service (KMS)
- AWS Identity and Access Management (IAM)
- AWS Lambda
- Amazon DynamoDB
- AWS CloudTrail
- Amazon CloudWatch
- Terraform
- Python
- Boto3
- PowerShell
- AWS CLI

## Documentation

| Document | Description |
|---|---|
| [Architecture](architecture/architecture.md) | Architecture, trust boundaries, and security controls |
| [Migration Guide](docs/migration-guide.md) | Migrating applications from insecure credential storage |
| [Rotation Setup](docs/rotation-setup.md) | Secret rotation workflow and configuration |
| [Incident Response](docs/incident-response.md) | Response procedures for exposed or compromised credentials |

## Security and Testing Considerations

All demonstration credentials are synthetic. The rotation backend is isolated from existing portfolio databases and does not require modification of existing RDS credentials.

Validation should cover:

- Authorized and unauthorized secret retrieval.
- KMS encryption and access restrictions.
- Application runtime secret retrieval.
- Secret version and staging-label transitions.
- Successful and failed rotation scenarios.
- CloudTrail audit events.
- Lambda execution logs and error handling.
- Repository checks for accidentally committed secrets.

## Cost Considerations

The solution uses managed AWS services with usage-based pricing. Costs can arise from Secrets Manager secret storage and API requests, customer-managed KMS key usage, Lambda execution, DynamoDB capacity and requests, and CloudWatch logging and monitoring.

Resource retention, log retention, and API request frequency should be configured according to the demonstration requirements.

## Disclaimer

This project is an educational cloud security engineering demonstration. Synthetic credentials and an isolated test backend are used to demonstrate secrets management and rotation concepts. Production deployments require environment-specific security reviews, operational controls, and integration testing.