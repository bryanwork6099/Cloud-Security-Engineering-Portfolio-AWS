# Project 05 — Secure Logging and Centralized Visibility

## 1. Project Overview

This project designs a centralized AWS security logging architecture
using a dedicated log archive account and a separate source/management
account.

The objective is to provide a protected, auditable location for
centralized security logs while applying least-privilege access,
encryption, retention controls, and cross-account separation.

## 2. Account Architecture

| Account | Account ID | Responsibility |
|---|---|---|
| Source / Management | 366554472163 | Generates and delivers security logs |
| Target / Log Archive | 666102402326 | Stores and protects centralized logs |

AWS Region: `ap-southeast-1`

AWS Organizations ID: `o-vdb7sab3n4`

## 3. Planned Architecture

The intended architecture includes:

- AWS Organizations integration.
- Organization-level AWS CloudTrail logging.
- AWS Config resource recording.
- VPC Flow Logs delivery.
- Centralized Amazon S3 log archive.
- AWS KMS encryption.
- S3 Versioning and Object Lock.
- Cross-account deployment and reader roles.
- CloudWatch monitoring and alarms.
- Log integrity and delivery validation.

## 4. Security Controls

### Identity and Access Management

Dedicated Project 05 IAM roles are designed for:

- Deployment operations.
- Cross-account archive management.
- Security log reading.
- AWS Config recording.

Cross-account trust policies use specific principals and separate
ExternalId values.

### Log Archive Protection

The planned archive bucket configuration includes:

- S3 Block Public Access.
- Bucket-owner-enforced object ownership.
- S3 Versioning.
- S3 Object Lock.
- 30-day default retention in GOVERNANCE mode.
- SSE-KMS encryption.
- Restricted bucket policies.
- TLS-only access.

GOVERNANCE mode is selected for testing. Authorized principals with
the required permissions can bypass governance retention, so this
mode is not equivalent to COMPLIANCE mode.

### Encryption

A dedicated customer-managed KMS key is planned for archive encryption.
Key rotation is enabled in the Terraform configuration.

### Least Privilege

IAM policies are scoped to Project 05 roles, resources, and required
service actions wherever practical.

## 5. Current Implementation Status

### Completed Local Preparation

- Project directory structure.
- Cross-account IAM trust policy templates.
- Deployment and reader permission policy templates.
- Terraform provider configuration.
- Terraform variables and outputs.
- S3 archive resource configuration.
- S3 archive bucket policy.
- KMS key and encryption configuration.
- Source-account AWS Config recorder IAM role configuration.
- Terraform initialization and formatting.
- Terraform validation.
- JSON syntax validation for IAM policy files.

### Deferred AWS Deployment

The target account currently displays an incomplete account setup state.
S3 and KMS API calls in that account returned service subscription
or activation errors.

The target account has therefore not been activated for this project.
No Project 05 archive bucket, KMS key, archive deployment role, or
reader role has been deployed there.

Terraform plan and apply are intentionally deferred until the target
account is operational and deployment is explicitly authorized.

## 6. Existing Source-Account Resources

Discovery identified existing VPC Flow Logs in the source account.

Both existing destinations are being preserved:

- Existing S3 Flow Logs destination.
- Existing CloudWatch Logs destination.

This project will avoid creating duplicate Flow Logs configurations
or modifying unrelated infrastructure.

No existing S3 buckets or Terraform state resources are being reused
as the new centralized archive.

## 7. Deployment Safety

The project follows these safeguards:

- No deployment to the inactive target account.
- No modification of the existing Project 01 cross-account role.
- No reuse of another IAM user's access keys.
- No modification of existing Terraform state storage.
- No deletion or replacement of existing Flow Logs destinations.
- No real ExternalId values or credentials committed to Git.
- No Terraform apply until account readiness and permissions are verified.

## 8. Completion Criteria

Project 05 will only be considered complete after:

1. Target-account service activation is completed.
2. Dedicated cross-account roles are deployed and validated.
3. Archive S3 and KMS resources are deployed.
4. CloudTrail, AWS Config, and Flow Logs delivery are configured.
5. Log access and retention controls are tested.
6. Monitoring and alerting are validated.
7. CLI evidence and screenshots are collected.
8. Documentation is finalized.
9. Project files and evidence are committed and pushed to the central GitHub repository.

## 9. Current Status

**Status:** Local architecture and Terraform preparation in progress.

**AWS deployment:** Deferred pending target-account activation.

**Validation:** Local Terraform and IAM JSON syntax checks completed.

**Evidence collection:** Pending.
