# Project 05 — AWS Centralized Security Logging

## Overview

This project designs a centralized AWS security logging architecture using separate source/management and target/log archive accounts.

The architecture is designed to centralize AWS activity logs, network traffic logs, and resource configuration records into a protected S3 archive.

The project emphasizes:

- Cross-account access isolation.
- Centralized security log storage.
- S3 Object Lock retention.
- AWS KMS encryption.
- CloudTrail log integrity validation.
- AWS Config resource configuration recording.
- Same-region, cross-account S3 replication for AWS Config records.
- Least-privilege IAM permissions.
- Monitoring and audit visibility.

**Current implementation status:** Local architecture, Terraform configuration, IAM policy templates, documentation, and Terraform validation are prepared. AWS deployment is deferred because the target archive account requires service activation. No Project 05 archive infrastructure has been provisioned.

---

## 1. Architecture

### Account structure

| Account | Account ID | Responsibility |
|---|---|---|
| Source / Management | `<SOURCE_ACCOUNT_ID>` | Generates and stages security telemetry |
| Target / Log Archive | `<ARCHIVE_ACCOUNT_ID>` | Stores and protects centralized security logs |

**AWS Region:** `ap-southeast-1`

**AWS Organizations ID:** `<ORGANIZATION_ID>`

### Planned architecture

```text
                    AWS Organizations
                            |
                Source / Management Account
                     <SOURCE_ACCOUNT_ID>
                            |
         +------------------+------------------+
         |                  |                  |
     CloudTrail         AWS Config        VPC Flow Logs
         |                  |                  |
         |             Config delivery         |
         |             to staging S3           |
         |                  |                  |
         |             Same-region S3          |
         |             cross-account           |
         |             replication             |
         |                  |                  |
         +------------------+------------------+
                            |
                            v
                  Target / Archive Account
                     <ARCHIVE_ACCOUNT_ID>
                            |
                 +----------------------+
                 |  S3 Security Archive |
                 |                      |
                 |  Versioning          |
                 |  Object Lock         |
                 |  SSE-KMS             |
                 |  Lifecycle           |
                 +----------------------+
                            |
                    Restricted IAM Access
                            |
                 Security Log Reader Role

                 Monitoring and Visibility
                            |
                     CloudWatch / SNS
```

This is the intended architecture, not a representation of deployed resources.

### Data delivery paths

| Source | Intended delivery path | Status |
|---|---|---|
| AWS CloudTrail | Direct delivery to archive S3 bucket | Terraform prepared; deployment deferred |
| AWS Config | Source-account staging S3 bucket, followed by same-region cross-account S3 replication | Terraform prepared; deployment deferred |
| VPC Flow Logs | Central archive delivery using approved S3 delivery permissions | Planned; existing destinations preserved |

The AWS Config staging bucket is located in the source account. It uses SSE-KMS encryption and S3 Versioning. It does not use Object Lock.

The destination archive bucket is located in the separate archive account. It is designed with S3 Versioning, SSE-KMS encryption, and default Object Lock retention.

### Replication scope

The AWS Config replication configuration is designed for:

- Same-region, cross-account replication.
- The source-account AWS Config object prefix.
- Destination encryption using the archive account KMS key.
- Restricted replication IAM permissions.
- Disabled delete-marker replication.

**Cross-region replication is not configured.** Same-region cross-account replication for AWS Config is a separate mechanism and is included in the prepared Terraform configuration.

---

## 2. Security Design

### Centralized S3 archive

The planned archive bucket will use:

- S3 Block Public Access.
- Bucket ownership controls.
- S3 Versioning.
- S3 Object Lock.
- Server-side encryption using AWS KMS.
- Restricted bucket policies.
- TLS-only access.
- Lifecycle management.

Planned Object Lock configuration:

| Setting | Value |
|---|---|
| Retention period | 30 days |
| Retention mode | GOVERNANCE |
| Versioning | Enabled |
| Encryption | SSE-KMS |
| Cross-region replication | Disabled |
| AWS Config replication | Same-region, cross-account |

GOVERNANCE mode protects retained object versions while allowing appropriately authorized principals to bypass retention when explicitly permitted. It is not equivalent to COMPLIANCE mode.

### Encryption

Customer-managed AWS KMS keys are planned for archive encryption and source-account AWS Config staging encryption.

The design includes:

- Key rotation.
- Restricted key policies.
- CloudTrail delivery permissions.
- VPC Flow Logs delivery permissions.
- AWS Config staging delivery permissions.
- S3 replication encryption permissions.
- Restricted archive-reader decryption permissions.
- S3 Bucket Keys for the staging and archive buckets.

### IAM access separation

The IAM design separates:

1. Source deployment operator.
2. Archive deployment role.
3. Archive reader role.
4. AWS Config recorder role.
5. Security reader role.

Cross-account trust is restricted to designated principals and unique project-specific ExternalId values.

The Terraform archive provider assumes the archive deployment role after Terraform has been started with source deployment-operator credentials.

The existing Project 01 cross-account audit role is not modified or reused for Project 05 deployment.

---

## 3. Logging Sources

### AWS CloudTrail

Planned capabilities:

- Organization-level activity logging.
- Management event collection.
- Centralized S3 delivery.
- Log file integrity validation.
- Digest file validation.

### AWS Config

Planned capabilities:

- Resource configuration recording.
- Configuration history.
- Delivery to a source-account staging bucket.
- Same-region, cross-account S3 replication to the archive account.
- SSE-KMS encryption.
- Restricted recorder and replication permissions.

The source staging bucket does not use Object Lock. Object Lock protection is configured on the destination archive bucket.

### VPC Flow Logs

The source environment already has two active Flow Logs destinations for the Project 02 VPC:

- Existing S3 destination.
- Existing CloudWatch Logs destination.

Both are preserved during Project 05 preparation.

Centralized archive delivery will be considered after the target archive account becomes operational. Existing Flow Logs will not be duplicated or removed prematurely.

---

## 4. Monitoring and Alerting

The planned monitoring design includes CloudWatch metrics and alarms for:

- Log delivery failures.
- Unauthorized archive access.
- Deletion attempts.
- Security-related access failures.
- Logging service health.

Monitoring and alerting infrastructure remains subject to deployment and validation.

---

## 5. Terraform Configuration

Terraform configuration is maintained in the `terraform/` directory.

The configuration includes:

- AWS provider and archive provider alias.
- Cross-account role assumption.
- Archive S3 bucket.
- Archive KMS key.
- Archive bucket policy.
- AWS Config staging bucket.
- AWS Config staging KMS key.
- AWS Config recorder and delivery channel.
- S3 replication IAM role and policy.
- Same-region cross-account S3 replication.
- IAM role permissions.
- Terraform outputs.

### Repository structure

```text
05-Centralized-Logging/
│
├── README.md
│
├── docs/
│   ├── architecture-and-security-controls.md
│   ├── cost-and-security-considerations.md
│   ├── deployment-and-validation-runbook.md
│   ├── iam-security-design.md
│   ├── log-integrity-and-retention.md
│   ├── monitoring-and-alerting.md
│   ├── project-overview.md
│   ├── testing-and-validation-report.md
│   └── troubleshooting-and-incident-response.md
│
├── evidence/
│   ├── cli/
│   │   └── README.md
│   └── screenshots/
│       └── README.md
│
├── iam/
│   ├── archive-role-permissions.json
│   ├── centralized-logging-trust.json
│   ├── config-recorder-trust.json
│   ├── deployment-operator-permissions.json
│   ├── deployment-operator-trust.json
│   ├── log-archive-reader-permissions.json
│   ├── log-archive-reader-trust.json
│   ├── security-reader-permissions.json
│   ├── security-reader-trust.json
│   └── user-assume-project05-roles.json
│
└── terraform/
    ├── .terraform.lock.hcl
    ├── config-staging.tf
    ├── iam-config-recorder.tf
    ├── kms.tf
    ├── outputs.tf
    ├── providers.tf
    ├── s3-archive-policy.tf
    ├── s3-archive.tf
    ├── s3-replication.tf
    ├── terraform.tfvars.example
    └── variables.tf
```

---

## 6. Validation

Local validation completed:

- Terraform formatting verification.
- Terraform configuration validation.
- IAM JSON syntax validation.
- IAM trust policy review.
- IAM permission policy review.
- Documentation consistency review.
- Git whitespace validation.

Terraform validation confirms that the local configuration is syntactically and structurally valid. It does not confirm AWS deployment permissions, service availability, or runtime delivery.

### Planned AWS validation

After deployment approval and target-account activation:

1. Verify source and archive account identities.
2. Verify cross-account role assumption.
3. Verify archive S3 bucket configuration.
4. Verify S3 Block Public Access.
5. Verify versioning and Object Lock.
6. Verify default retention mode and duration.
7. Verify SSE-KMS encryption.
8. Verify AWS Config staging delivery.
9. Verify same-region cross-account replication.
10. Verify replicated object encryption and retention.
11. Verify CloudTrail delivery and integrity validation.
12. Verify VPC Flow Logs delivery.
13. Verify reader role access restrictions.
14. Verify monitoring and alerting.

---

## 7. Deployment Status and Limitations

The project is currently prepared locally and has not been deployed.

The target archive account requires service activation before cross-account deployment can proceed.

The following remain pending:

- Target archive account activation.
- Cross-account IAM role deployment.
- Archive bucket creation.
- KMS key deployment.
- AWS Config staging bucket deployment.
- AWS Config recorder activation.
- S3 replication deployment.
- Centralized log delivery.
- Object Lock runtime verification.
- CloudTrail integrity validation.
- Reader access testing.
- Monitoring and alerting validation.
- CLI evidence collection.
- Screenshots.

The project must not be described as fully deployed or operational until these activities have been completed and verified.

---

## 8. Cost and Security Considerations

The design prioritizes:

- Least-privilege IAM permissions.
- Separation of source and archive administration.
- S3 Object Lock retention.
- KMS encryption.
- Same-region replication for AWS Config.
- Preservation of existing logging infrastructure.
- Avoidance of unnecessary cross-region replication.
- Lifecycle management and storage cost awareness.

The project uses a 30-day GOVERNANCE retention configuration for testing purposes.

Cross-region replication remains disabled.

Existing logging infrastructure is preserved to avoid unnecessary operational changes and duplicated costs.

---

## 9. Future Improvements

Potential future improvements include:

- CloudTrail digest validation automation.
- AWS Config compliance evaluation.
- S3 archive monitoring enhancements.
- Automated log delivery health checks.
- Security Hub integration.
- SIEM integration.
- Dedicated archive-account alerting.
- Disaster recovery and cross-region replication assessment.
- Automated evidence collection.

---

## 10. Skills Demonstrated

This project demonstrates practical cloud security engineering concepts:

- AWS multi-account security architecture.
- IAM cross-account role assumption.
- External ID trust restrictions.
- S3 security and retention controls.
- AWS KMS key policies.
- AWS Config recording and delivery.
- S3 cross-account replication.
- CloudTrail centralized logging.
- VPC Flow Logs architecture.
- Terraform infrastructure as code.
- Security validation and documentation.
- Cost-aware cloud architecture.

**Project status:** Local configuration and documentation prepared. AWS deployment and runtime validation deferred.