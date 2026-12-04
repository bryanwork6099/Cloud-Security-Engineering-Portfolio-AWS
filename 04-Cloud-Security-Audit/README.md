# Project 04 — Cloud Security Audit

## Overview

This project demonstrates a read-only AWS security posture assessment using Prowler. It evaluates AWS configurations against security best practices and selected compliance-oriented checks, generates structured findings, and independently validates selected observations using AWS CLI.

The objective is to identify potential security weaknesses, assess their impact, and prioritize further investigation.

The assessment uses a dedicated IAM audit role with the AWS-managed `SecurityAudit` and `ViewOnlyAccess` policies. No automatic remediation was performed.

This project does not certify regulatory compliance or establish that every failed finding represents an exploitable vulnerability.

**Project Status:** Completed and published.

## Objectives

- Establish a dedicated read-only IAM role for security assessment.
- Execute Prowler against the selected AWS Region.
- Evaluate AWS configurations against security best practices.
- Analyze findings by severity, AWS service, and security domain.
- Independently validate selected findings using AWS CLI.
- Generate sanitized evidence suitable for public portfolio publication.
- Document assessment methodology, findings, limitations, and recommendations.

## Architecture

```text
Windows 11 Workstation
        |
        | AWS CLI: prowler-audit
        |
        v
AWS STS AssumeRole
        |
        v
ProwlerAuditRole
        |
        +-- SecurityAudit
        |
        +-- ViewOnlyAccess
        |
        v
Prowler 5.53.0 (Docker)
        |
        v
AWS Configuration Assessment
        |
        +-- CSV Report
        +-- HTML Report
        +-- OCSF JSON Report
        +-- Compliance-oriented Exports
        |
        v
Local Report Analysis
        |
        v
Sanitized Findings Register
        |
        v
AWS CLI Live Validation
        |
        v
Published Documentation and Evidence
```

## Technology Stack

| Area | Technology |
|---|---|
| Cloud Platform | Amazon Web Services |
| Security Assessment | Prowler 5.53.0 |
| Container Runtime | Docker |
| Identity and Access | AWS IAM, STS AssumeRole |
| Assessment Permissions | SecurityAudit, ViewOnlyAccess |
| Cloud Management | AWS CLI |
| Automation | PowerShell |
| Evidence Processing | PowerShell, CSV, JSON |
| Version Control | Git and GitHub |

## Assessment Scope

| Attribute | Value |
|---|---|
| Assessment Date | 4 December 2026 |
| AWS Region | ap-southeast-1 |
| Assessment Tool | Prowler 5.53.0 |
| Execution Method | Docker |
| AWS Identity | Dedicated assumed audit role |
| Checks Executed | 677 |
| CSV Result Records | 3,110 |
| Remediation Performed | No |

The assessment was performed against the selected AWS Region. It should not be interpreted as a complete multi-Region or organization-wide security assessment.

## Initial Assessment Results

| Result | Count |
|---|---:|
| PASS | 2,305 |
| FAIL | 799 |
| MANUAL | 6 |
| **Total** | **3,110** |

### Failed Results by Severity

| Severity | Failed Records |
|---|---:|
| Critical | 3 |
| High | 336 |
| Medium | 284 |
| Low | 176 |
| **Total** | **799** |

The assessment produced 146 distinct failed service/check groups in the sanitized findings register.

A failed check indicates that the evaluated configuration did not satisfy the check's expected condition. It does not automatically establish that a resource is exploitable or that a security incident has occurred.

## Key Security Areas Identified

- IAM administrative permissions and privilege boundaries.
- IAM role trust relationships and MFA posture.
- CloudWatch Logs sensitive-data detection and masking.
- Network ACL ingress configuration.
- CloudTrail audit logging coverage.
- GuardDuty threat detection coverage.
- EBS default encryption.
- EC2 Instance Metadata Service configuration.
- ECS container hardening and logging.
- CloudFront origin configuration.
- Secrets Manager rotation.
- Backup and recovery controls.

Refer to [Security Findings Matrix](docs/security-findings-matrix.md) for detailed interpretation and recommendations.

## Independent CLI Validation

Selected findings were independently validated using read-only AWS CLI commands in `ap-southeast-1`.

Key observations:

- EBS default encryption was disabled.
- No GuardDuty detector was returned.
- No CloudTrail trail was returned.
- A network ACL allowed all IPv4 sources and protocols on ingress.
- Account-level EC2 metadata defaults did not explicitly show an IMDSv2-required setting.
- Both inspected running EC2 instances already had `HttpTokens=required`.

These observations are limited to the selected Region and the resources inspected during validation.

Refer to [Validation Report](docs/validation-report.md) and the CLI evidence directory for the validation details.

## Security and Evidence Handling

- Raw Prowler reports are retained locally and excluded from Git.
- The IAM trust policy is excluded from Git.
- Public evidence contains aggregate findings only.
- Account identifiers, resource identifiers, ARNs, and individual IAM identities are excluded from the sanitized findings register.
- AWS credentials, access keys, session tokens, passwords, and private keys must never be committed.
- No automatic remediation was enabled or performed.
- No external report upload was configured.

## Project Structure

```text
04-Cloud-Security-Audit/
├── README.md
├── docs/
│   ├── technical-design.md
│   ├── security-findings-matrix.md
│   ├── validation-report.md
│   └── operational-runbook.md
├── evidence/
│   ├── cli/
│   │   ├── README.md
│   │   └── run-20261204-154726/
│   │       ├── audit-summary.json
│   │       ├── live-validation-20261204.txt
│   │       └── sanitized-findings-register.csv
│   └── screenshots/
│       ├── README.md
│       ├── live-cli-validation.png
│       ├── prowler-assessment-summary.png
│       └── failed-findings-by-service.png
└── reports/  (local only; excluded from Git)
```

Raw reports and local IAM configuration are intentionally excluded from the published project structure.

## Limitations

- The assessment covers the selected AWS Region, not necessarily every Region.
- Findings represent a point-in-time assessment.
- Some findings require manual investigation and business context.
- Some checks may not apply to standalone AWS accounts or specific organizational architectures.
- A missing AWS Backup plan does not prove that native RDS automated backups are absent.
- Cross-account access is not inherently insecure; intended principals and conditions must be reviewed.
- Missing CloudWatch data protection policies do not prove sensitive information is present in logs.
- Compliance-oriented reports do not constitute compliance certification.
- The Prowler scan completed and generated reports, although the Docker process returned a non-zero exit code. The precise cause remains under investigation.

## Disclaimer

This project is an independently developed learning and portfolio exercise. It is not a production security audit, penetration test, compliance certification, or representation of an employer's infrastructure.
