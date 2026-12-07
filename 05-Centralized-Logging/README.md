# Project 05 — Secure Logging and Centralized Visibility

## Project Overview

This project prepares a centralized AWS security logging and visibility architecture designed to improve auditability, log integrity, retention enforcement, and security monitoring across AWS accounts.

The architecture separates the source management account from a dedicated archive account. It is designed to centralize AWS activity logs, network traffic logs, and resource configuration records into a protected S3 archive.

The project emphasizes:

- Centralized security log storage.
- Cross-account access isolation.
- S3 Object Lock retention.
- AWS KMS encryption.
- CloudTrail log integrity validation.
- AWS Config resource monitoring.
- VPC Flow Logs collection.
- CloudWatch monitoring and alerting.
- Least-privilege IAM access.
- CLI-based validation and evidence collection.

**Current implementation status:** Local architecture, Terraform configuration, IAM policy templates, documentation, and Terraform validation are prepared. AWS deployment is deferred because the target archive account requires service activation.

---

## 1. Architecture

### Account separation

| Role | AWS account | Purpose |
|---|---|---|
| Source / Management | `366554472163` | Source AWS environment and logging services |
| Target / Archive | `666102402326` | Dedicated centralized security log archive |

AWS Organizations:

`o-vdb7sab3n4`

### Planned architecture

```text
                 AWS Organizations
                         |
             Source / Management Account
                  366554472163
                         |
        +----------------+----------------+
        |                |                |
    CloudTrail       AWS Config      VPC Flow Logs
        |                |                |
        +----------------+----------------+
                         |
                 Cross-Account Delivery
                         |
                         v
               Target / Archive Account
                  666102402326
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
| Cross-region replication | Deferred / Disabled |

GOVERNANCE mode protects retained object versions while allowing appropriately authorized principals to bypass retention when explicitly permitted. It is not equivalent to COMPLIANCE mode.

### Encryption

A customer-managed AWS KMS key is planned for archive encryption.

The design includes:

- Key rotation.
- Restricted key policy.
- CloudTrail delivery permissions.
- VPC Flow Logs delivery permissions.
- AWS Config delivery permissions.
- Restricted archive-reader decryption permissions.
- S3 Bucket Keys.

### IAM access separation

The IAM design separates:

1. Source deployment operator.
2. Archive deployment role.
3. Archive reader role.
4. AWS Config recorder role.
5. Security reader role.

Cross-account trust is restricted to designated principals and unique project-specific ExternalId values.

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
- Delivery to centralized archive storage.
- Restricted recorder permissions.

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

SNS notifications are intended for security monitoring and incident response.

CloudWatch and SNS resources for Project 05 have not yet been deployed.

---

## 5. Repository Structure

```text
05-Centralized-Logging/
│
├── README.md
│
├── terraform/
│   ├── providers.tf
│   ├── variables.tf
│   ├── kms.tf
│   ├── s3-archive.tf
│   ├── s3-archive-policy.tf
│   ├── iam-config-recorder.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   └── .terraform.lock.hcl
│
├── iam/
│   ├── archive-role-permissions.json
│   ├── centralized-logging-trust.json
│   ├── config-recorder-s3-permissions.json
│   ├── config-recorder-trust.json
│   ├── deployment-operator-permissions.json
│   ├── deployment-operator-trust.json
│   ├── log-archive-reader-permissions.json
│   ├── log-archive-reader-trust.json
│   ├── security-reader-permissions.json
│   ├── security-reader-trust.json
│   └── user-assume-project05-roles.json
│
├── docs/
│   ├── project-overview.md
│   ├── architecture-and-security-controls.md
│   ├── deployment-and-validation-runbook.md
│   ├── iam-security-design.md
│   ├── log-integrity-and-retention.md
│   ├── monitoring-and-alerting.md
│   ├── troubleshooting-and-incident-response.md
│   ├── cost-and-security-considerations.md
│   └── testing-and-validation-report.md
│
└── evidence/
    ├── cli/
    │   └── README.md
    │
    └── screenshots/
        └── README.md
```

---

## 6. Terraform Preparation

Terraform is used to prepare the archive infrastructure and selected source-side IAM components.

Current Terraform resources cover:

- S3 archive bucket.
- S3 public access block.
- S3 ownership controls.
- S3 versioning.
- S3 Object Lock configuration.
- S3 archive bucket policy.
- KMS key.
- KMS alias.
- S3 server-side encryption configuration.
- AWS Config recorder IAM role.
- AWS Config recorder role policy attachment.
- AWS Config recorder S3 permission.

Terraform provider configuration supports a separate archive-account role through an aliased provider.

The archive role must be established and verified before Terraform can use that provider.

**Terraform validation:** `terraform fmt -check -recursive` and `terraform validate` passed during local preparation.

No Terraform plan or apply has been performed.

---

## 7. Implementation Status

| Component | Status |
|---|---|
| Architecture design | Prepared |
| Source account discovery | Completed |
| Target account discovery | Completed |
| IAM policy and trust templates | Prepared |
| Terraform configuration | Prepared |
| Terraform formatting validation | Passed |
| Terraform validation | Passed |
| IAM JSON syntax validation | Passed |
| Technical documentation | Prepared |
| CLI evidence guidance | Prepared |
| Screenshot evidence guidance | Prepared |
| Target account service activation | Deferred |
| Cross-account deployment roles | Pending |
| Central S3 archive | Pending |
| KMS key deployment | Pending |
| CloudTrail organization trail | Pending |
| AWS Config recorder and delivery | Pending |
| Centralized Flow Logs destination | Pending |
| CloudWatch alarms and SNS | Pending |
| Deployment security testing | Pending |
| Final evidence collection | Pending |

### Target account activation constraint

The target account is present in AWS Organizations but its S3 and KMS service access is not yet activated.

S3 returned `NotSignedUp` and KMS returned `SubscriptionRequiredException` during discovery.

Target account activation and deployment were intentionally deferred.

No target-account infrastructure deployment should be attempted until activation is explicitly resumed.

---

## 8. Validation Strategy

When deployment resumes, validation will include:

1. Verify source and target AWS identities.
2. Verify cross-account role assumption.
3. Verify S3 Block Public Access.
4. Verify versioning and Object Lock.
5. Verify default retention mode and duration.
6. Verify SSE-KMS encryption.
7. Verify bucket and KMS policies.
8. Verify CloudTrail delivery and log file integrity.
9. Verify AWS Config recording and delivery.
10. Verify VPC Flow Logs delivery.
11. Verify restricted archive-reader access.
12. Test unauthorized access denial.
13. Test retention and deletion protection.
14. Verify CloudWatch alarm behavior.
15. Verify SNS notification delivery.

All validation must use authorized identities and controlled test data.

---

## 9. Cost and Operational Considerations

Potential cost components include:

- S3 storage and requests.
- KMS key usage.
- CloudTrail management events.
- AWS Config recording and evaluations.
- CloudWatch Logs ingestion and retention.
- CloudWatch alarms and metrics.
- SNS notifications.
- Cross-account and cross-region data transfer where applicable.

The project uses a 30-day GOVERNANCE retention configuration for testing purposes.

Cross-region replication remains disabled.

Existing logging infrastructure is preserved to avoid unnecessary operational changes and duplicated costs.

---

## 10. Documentation and Evidence

Detailed technical documentation is available under `docs/`.

The documentation covers:

- Architecture and security controls.
- Deployment and validation.
- IAM trust and permissions.
- Log integrity and retention.
- Monitoring and alerting.
- Troubleshooting and incident response.
- Cost and security considerations.
- Testing and validation status.

Evidence guidance is available under:

- `evidence/cli/README.md`
- `evidence/screenshots/README.md`

Evidence must represent actual configurations and test results. Planned features must not be presented as deployed.

---

## 11. Security Principles Demonstrated

This project is designed to demonstrate practical understanding of:

- AWS multi-account security architecture.
- Centralized audit logging.
- Cross-account IAM trust.
- Least-privilege permissions.
- S3 Object Lock and retention.
- KMS encryption and key policies.
- CloudTrail log integrity.
- AWS Config resource monitoring.
- VPC Flow Logs.
- CloudWatch monitoring.
- Security incident response.
- Infrastructure as Code validation.
- Security evidence management.

---

## 12. Final Status

**Project 05 — Preparation Phase**

The architecture, Terraform configuration, IAM templates, documentation, and local validation are prepared.

AWS deployment, cross-account delivery, operational monitoring, and deployment-dependent security testing remain pending until target-account service activation is completed.

The project will only be marked complete after deployment, security validation, evidence collection, and GitHub publication have been completed.