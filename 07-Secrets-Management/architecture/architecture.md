# Project 07 — Secrets Management and Credential Hygiene

## 1. Overview

This project demonstrates secure secrets management and credential hygiene using AWS-native security services and automation.

The solution centralizes application credentials in AWS Secrets Manager, protects sensitive information with a customer-managed AWS KMS key, enforces least-privilege access through IAM, and demonstrates automated credential rotation using AWS Lambda.

A Python application retrieves credentials securely at runtime through the AWS SDK for Python (Boto3), avoiding hardcoded secrets and credentials stored in source code.

The architecture also incorporates CloudTrail auditing and CloudWatch monitoring to support security visibility, operational monitoring, and incident investigation.

All demonstration credentials are synthetic. Existing portfolio secrets, databases, IAM roles, and encryption keys remain separate from this solution.

## 2. Architecture Objectives

- Centralize application secrets in AWS Secrets Manager.
- Encrypt sensitive credentials using a dedicated customer-managed KMS key.
- Apply least-privilege IAM permissions to application and automation identities.
- Retrieve secrets dynamically at runtime using Boto3.
- Demonstrate automated credential rotation.
- Maintain secret version history and staging-label management.
- Audit secrets management operations through AWS CloudTrail.
- Monitor rotation execution and operational failures through Amazon CloudWatch.
- Demonstrate secure credential migration and leaked-secret incident response.

## 3. AWS Services and Components

| Component | Responsibility |
|---|---|
| AWS Secrets Manager | Centralized secret storage, versioning, and rotation coordination |
| AWS KMS | Customer-managed encryption key for protecting application secrets |
| AWS IAM | Least-privilege permissions for application and automation workloads |
| AWS Lambda | Executes the automated secret rotation workflow |
| Amazon DynamoDB | Provides an isolated synthetic credential backend for rotation demonstrations |
| AWS CloudTrail | Records Secrets Manager and related management API activity |
| Amazon CloudWatch | Provides Lambda execution logs, operational monitoring, and security visibility |
| Python and Boto3 | Retrieves application secrets securely at runtime |

## 4. Architecture Design

### 4.1 Centralized Secret Storage

Application credentials are stored in AWS Secrets Manager rather than embedded in application source code or committed to version control.

The dedicated secret identifier is:

`project07/app/database/credentials`

The secret uses a structured JSON format containing synthetic application credential information.

Secrets Manager provides centralized access control, encrypted storage, version management, and integration with automated rotation.

### 4.2 Customer-Managed Encryption

A dedicated customer-managed AWS KMS key protects the Project 07 secret.

The key is separate from AWS-managed service keys and encryption keys used by other portfolio projects.

Access to the key is controlled through its key policy and IAM permissions.

The application and rotation identities receive only the cryptographic permissions required for their respective operations.

### 4.3 Least-Privilege Application Access

The application uses a dedicated IAM role:

`Project07-Secrets-App-Role`

The role grants access only to the designated Project 07 secret and the required KMS decryption operation.

The application retrieves credentials through Boto3 at runtime.

Secret values are not embedded in source files, command-line arguments, or application logs.

### 4.4 Automated Credential Rotation

A dedicated AWS Lambda function coordinates the Secrets Manager rotation lifecycle.

The rotation workflow follows the four standard Secrets Manager stages:

1. `createSecret` — Generates a new synthetic credential and stores it as a pending secret version.
2. `setSecret` — Updates the isolated synthetic backend with the new credential.
3. `testSecret` — Validates that the new credential works against the backend.
4. `finishSecret` — Promotes the pending version to the current version after successful validation.

The rotation function uses a separate IAM execution role with permissions restricted to the Project 07 secret, encryption key, and required backend operations.

The synthetic backend demonstrates credential synchronization without modifying existing portfolio databases or production systems.

### 4.5 Audit and Monitoring

AWS CloudTrail records Secrets Manager management API activity, including secret creation, retrieval, updates, and rotation operations.

Amazon CloudWatch provides Lambda execution logs and supports monitoring of rotation failures and operational anomalies.

Secret values and sensitive credential material must never be written to CloudWatch logs.

## 5. Security Controls

| Security Area | Control |
|---|---|
| Secret storage | Centralized storage in AWS Secrets Manager |
| Encryption | Dedicated customer-managed AWS KMS key |
| Identity security | Dedicated application and rotation IAM roles |
| Authorization | Resource-scoped least-privilege IAM policies |
| Credential retrieval | Runtime retrieval through Boto3 |
| Credential rotation | Automated four-step rotation workflow |
| Version management | Secrets Manager version staging labels |
| Audit logging | CloudTrail management event recording |
| Operational monitoring | CloudWatch Lambda logs and monitoring |
| Repository security | No real credentials, access keys, or secret values committed to Git |
| Environment isolation | Dedicated Project 07 resource namespace and synthetic test backend |

## 6. Trust Boundaries

The architecture separates the application, secrets storage, encryption, and rotation components.

- The application identity can retrieve the designated secret but cannot administer unrelated secrets or modify the KMS key.
- The rotation identity can perform the operations necessary to rotate the designated secret and update the synthetic backend.
- The KMS key policy restricts cryptographic operations to authorized identities.
- The synthetic backend is isolated from existing portfolio databases.
- CloudTrail and CloudWatch provide audit and operational visibility without exposing credential values.

## 7. Credential Hygiene

The solution demonstrates the security risks associated with:

- Hardcoded credentials in application source code.
- Passwords and access keys committed to Git repositories.
- Shared environment files containing reusable credentials.
- Excessively privileged application identities.
- Long-lived credentials without rotation.
- Sensitive values exposed through application logs or command output.

The secure implementation replaces these patterns with centralized secret storage, runtime retrieval, least-privilege authorization, and controlled rotation.

## 8. Operational Considerations

- Secret retrieval should use a controlled caching strategy to reduce unnecessary API requests.
- Rotation should be validated before a new version becomes current.
- Failed rotation operations should be investigated before retrying.
- IAM permissions and KMS key policies should be reviewed periodically.
- Secret access and rotation events should be retained and monitored.
- Synthetic credentials should be used for demonstrations and automated testing.
- Resource lifecycle and retention settings should be reviewed to manage AWS costs.

## 9. Expected Security Outcomes

The architecture demonstrates how AWS-native services can reduce credential exposure, centralize secrets administration, enforce least-privilege access, automate credential rotation, and improve auditability.

It provides a reusable foundation for integrating secure secrets management into cloud-hosted applications and automated deployment workflows.