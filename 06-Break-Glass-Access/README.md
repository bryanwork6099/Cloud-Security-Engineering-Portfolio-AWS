# Project 06 — AWS Break-Glass Access and Emergency Controls

## Overview

This project implements a controlled emergency-access architecture for AWS using MFA-protected IAM role assumption, temporary STS credentials, centralized CloudTrail auditing, CloudWatch security monitoring, and SNS email notifications.

The design separates normal IAM identity usage from emergency administrative access. A dedicated emergency role provides elevated permissions only through an MFA-protected trust relationship and time-limited STS sessions.

Infrastructure is managed and validated using Terraform and AWS CLI. The completed implementation, documentation, and sanitized validation evidence are published in the central AWS Cloud Security Engineering Portfolio repository.

## Objectives

- Establish a dedicated emergency-access IAM role.
- Require MFA before emergency role assumption.
- Restrict emergency sessions to a maximum of one hour.
- Record AWS management activity using multi-Region CloudTrail.
- Store audit records in a dedicated protected S3 bucket.
- Deliver CloudTrail events to CloudWatch Logs.
- Detect selected IAM policy changes, failed console logins, and CloudTrail configuration changes.
- Deliver security notifications through Amazon SNS.
- Manage and validate infrastructure using Terraform.

## Architecture

```mermaid
flowchart TD
    A["Authorized IAM User"] --> B["MFA Authentication"]
    B --> C["STS AssumeRole"]
    C --> D["Break-Glass Emergency Role"]
    D --> E["Temporary Administrative Session"]

    E --> F["AWS Management Events"]
    F --> G["CloudTrail Multi-Region Trail"]

    G --> H["Amazon S3 Audit Bucket"]
    G --> I["CloudWatch Logs"]

    I --> J["CloudWatch Metric Filters"]
    J --> K["CloudWatch Alarms"]
    K --> L["Amazon SNS"]
    L --> M["Email Notification"]

    N["Terraform"] --> O["AWS Infrastructure"]
    O --> D
    O --> G
    O --> H
    O --> I
    O --> J
    O --> K
    O --> L
```

## AWS Services

| Service | Purpose |
|---|---|
| AWS IAM | Emergency role and trust-policy enforcement |
| AWS MFA | Additional authentication requirement |
| AWS STS | Temporary emergency role credentials |
| AWS CloudTrail | Multi-Region management event auditing |
| Amazon S3 | Audit log and digest storage |
| Amazon CloudWatch Logs | Centralized searchable audit records |
| Amazon CloudWatch | Metric filters and security alarms |
| Amazon SNS | Email alert delivery |
| Terraform | Infrastructure as Code |

## Security Controls

### 1. MFA-Protected Emergency Access

The existing designated IAM identity is authorized to assume the dedicated emergency role.

The role trust policy requires MFA:

```json
{
  "Bool": {
    "aws:MultiFactorAuthPresent": "true"
  }
}
```

The role has:

- A dedicated trust relationship.
- MFA-required role assumption.
- A maximum session duration of 3,600 seconds.
- The AWS-managed `AdministratorAccess` policy.

The emergency role is intended for authorized break-glass use, not routine administration.

### 2. CloudTrail Audit Logging

The CloudTrail trail is configured with:

- Multi-Region logging.
- Global service event support.
- Read and write management events.
- Log file validation.
- S3 audit storage.
- CloudWatch Logs delivery.

Data events are not enabled.

### 3. S3 Audit Storage

The dedicated audit bucket uses:

- S3 Block Public Access.
- Default SSE-S3 encryption.
- Bucket versioning.
- A restricted CloudTrail service-principal bucket policy.
- Source ARN and source account conditions.

### 4. CloudWatch Security Monitoring

Three metric filters and alarms monitor selected security events.

| Detection | CloudWatch alarm |
|---|---|
| IAM policy-management changes | `Project06-IAM-Policy-Changes` |
| Failed console authentication | `Project06-Console-Login-Failures` |
| CloudTrail configuration changes | `Project06-CloudTrail-Configuration-Changes` |

The alarms use a threshold of one matching event within a 300-second period.

The IAM policy detection filter covers the specific policy-management API events configured in the project; it does not represent comprehensive detection of every IAM security change.

### 5. SNS Notifications

CloudWatch alarms publish notifications to the dedicated SNS topic:

`Project06-BreakGlass-Alerts`

A confirmed email subscription receives notifications when configured alarms enter the `ALARM` state.

## Repository Structure

```text
06-Break-Glass-Access/
│
├── README.md
│
├── docs/
│   ├── architecture.md
│   ├── implementation.md
│   ├── security-validation.md
│   └── cost-and-operations.md
│
├── terraform/
│   ├── versions.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── terraform.tfvars.example
│   ├── s3.tf
│   ├── cloudwatch.tf
│   ├── cloudtrail.tf
│   ├── iam.tf
│   ├── monitoring.tf
│   ├── imports.tf
│   └── .terraform.lock.hcl
│
├── scripts/
│   └── collect-evidence.ps1
│
└── evidence/
    ├── cli/
    │   ├── README.md
    │   ├── .gitignore
    │   └── run-20261208-115221-public/
    │       ├── 01-identity.json
    │       ├── 02-cloudtrail-trail.json
    │       ├── 03-cloudtrail-status.json
    │       ├── 04-cloudtrail-selectors.json
    │       ├── 05-s3-public-access-block.json
    │       ├── 06-s3-versioning.json
    │       ├── 07-s3-encryption.json
    │       ├── 08-cloudwatch-log-group.json
    │       ├── 09-cloudwatch-metric-filters.json
    │       ├── 10-cloudwatch-alarms.json
    │       ├── 11-emergency-role.json
    │       ├── 12-emergency-role-policies.json
    │       ├── 13-cloudtrail-delivery-role.json
    │       ├── 14-cloudtrail-delivery-policies.json
    │       ├── 15-sns-topic-attributes.json
    │       ├── 16-terraform-validate.txt
    │       ├── 17-terraform-state-list.txt
    │       ├── 18-terraform-final-plan.txt
    │       └── README.txt
    │
    └── screenshots/
        ├── 01-emergency-iam-role.png
        ├── 02-emergency-role-trust-relationship.png
        ├── 03-emergency-role-permissions.png
        ├── 04-cloudtrail-multi-region-trail.png
        ├── 05-s3-audit-bucket-security.png
        ├── 06-cloudwatch-log-group-retention.png
        ├── 07-cloudwatch-metric-filters-01.png
        ├── 07-cloudwatch-metric-filters-02.png
        ├── 08a-cloudwatch-cloudtrail-configuration-changes.png
        ├── 08b-cloudwatch-console-login-failures.png
        ├── 08c-cloudwatch-iam-policy-changes.png
        ├── 09-sns-alert-topic.png
        └── 10-iam-user-mfa-enabled.png
```

The CLI evidence directory contains sanitized AWS configuration and validation outputs. The original unsanitized evidence runs are excluded from source control.

The screenshots directory contains 13 supporting AWS Console captures. Sensitive account and identity information has been redacted before publication. The screenshots directory does not contain a separate README file.

## Validation Results

The following validation activities were completed:

| Validation | Result |
|---|---|
| MFA registration and console authentication | PASS |
| Emergency role assumption with MFA | PASS |
| Emergency role assumption without MFA | DENIED AS EXPECTED |
| IAM trust policy validation | PASS |
| CloudTrail configuration and logging | PASS |
| S3 audit storage controls | PASS |
| CloudWatch Logs delivery | PASS |
| CloudTrail configuration alarm and SNS email | PASS |
| Console login failure alarm and SNS email | PASS |
| IAM policy alarm configuration | PASS |
| SNS subscription and test notification | PASS |
| Terraform validation | PASS |
| Terraform final drift review | NO CHANGES |

The CloudTrail configuration alarm and console login failure alarm were both tested end-to-end, including SNS email delivery.

The IAM policy alarm was validated through configuration inspection, but was not deliberately triggered through a policy modification.

Refer to [Security Validation](docs/security-validation.md) for detailed test methods and results.

## Documentation

- [Architecture](docs/architecture.md)
- [Implementation](docs/implementation.md)
- [Security Validation](docs/security-validation.md)
- [Cost and Operations](docs/cost-and-operations.md)
- [CLI Evidence](evidence/cli/README.md)

## Deployment and Validation

Terraform configuration is located in the `terraform/` directory.

Initialize the working directory:

```powershell
terraform init -input=false
```

Validate the configuration:

```powershell
terraform validate
```

Review the proposed infrastructure changes:

```powershell
terraform plan
```

Review all proposed changes before applying them. The Terraform configuration represents existing deployed infrastructure and includes resource import definitions. It should not be treated as a fresh deployment template without reviewing its state and import requirements.

## Security and Cost Considerations

- Emergency administrative permissions are restricted to a dedicated MFA-protected role.
- Temporary STS sessions are limited to one hour.
- Audit logs are stored in a dedicated S3 bucket.
- CloudWatch Logs retention is configured for 90 days.
- Data events are excluded to control event volume and cost.
- CloudWatch Logs ingestion, S3 storage, alarm usage, and SNS delivery may incur charges.
- Terraform state, saved plans, actual variable files, credentials, MFA secrets, and unsanitized evidence must not be committed.
- Published evidence is sanitized to avoid exposing account identifiers, IAM identities, and sensitive configuration values.

See [Cost and Operations](docs/cost-and-operations.md) for further details.

## Scope and Limitations

This project does not implement automated session revocation, automated incident remediation, root-account activity alarms, security group change alarms, comprehensive IAM event detection, or CloudTrail data-event collection.

These exclusions define the scope of this implementation and its validation.

## Conclusion

Project 06 demonstrates a practical AWS emergency-access security design combining MFA enforcement, temporary administrative access, centralized audit logging, security event monitoring, and notification delivery.

It provides an auditable and infrastructure-as-code-managed approach to controlled emergency access in AWS. The implementation, documentation, Terraform configuration, sanitized CLI evidence, and supporting screenshots are published in the central AWS Cloud Security Engineering Portfolio repository.
