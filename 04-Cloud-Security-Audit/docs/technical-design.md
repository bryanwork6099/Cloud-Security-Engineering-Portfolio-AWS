# Technical Design — Cloud Security Audit

## 1. Purpose

This document describes the technical architecture and security design of the AWS Cloud Security Audit project.

The solution uses Prowler to evaluate AWS configurations against security best practices and selected compliance-oriented controls.

The assessment separates the operator identity from the audit role, executes the scanner in Docker, and stores generated reports locally for analysis.

## 2. Scope

The project covers:

- Dedicated IAM role creation for security assessment.
- STS role assumption through an AWS CLI profile.
- Prowler execution in Docker.
- AWS configuration assessment in `ap-southeast-1`.
- CSV, HTML, and OCSF report generation.
- Aggregate findings analysis.
- Independent AWS CLI validation of selected findings.
- Sanitized evidence preparation and documentation.

The project does not include:

- Automatic remediation.
- Security Hub onboarding.
- AWS Config onboarding.
- Organization-wide or multi-Region assurance.
- Production compliance certification.

## 3. Identity Architecture

The operator uses the authorized AWS CLI identity to assume a dedicated IAM role.

The role trust policy permits the designated operator IAM principal to perform:

`sts:AssumeRole`

The role is named:

`ProwlerAuditRole`

The following AWS managed policies are attached:

| Policy | Purpose |
|---|---|
| SecurityAudit | Read-oriented security assessment permissions |
| ViewOnlyAccess | Read-only visibility into supported AWS services |

The role is intended for read-only assessment. AWS managed policy contents may evolve over time, so its effective permissions should be reviewed periodically.

The role assumption is configured through the AWS CLI profile:

`prowler-audit`

No other IAM user's access keys or credentials are used by this project.

## 4. Execution Architecture

Prowler runs inside a Docker container.

The local AWS configuration directory is mounted read-only into the container, while the report output directory is mounted separately for report persistence.

The container uses the `prowler-audit` profile to assume the dedicated IAM role through AWS STS.

### Assessment Flow

```text
Operator Workstation
        |
        v
AWS CLI Profile
(prowler-audit)
        |
        v
AWS STS AssumeRole
        |
        v
ProwlerAuditRole
        |
        v
Docker Container
        |
        v
Prowler AWS Provider
        |
        v
Selected AWS Region
(ap-southeast-1)
        |
        v
Local Report Directory
```

The AWS configuration mount is read-only. Assessment reports are written to the separate output directory.

## 5. Assessment Outputs

Prowler generated the following report formats:

| Format | Purpose |
|---|---|
| CSV | Structured findings analysis |
| HTML | Human-readable assessment report |
| OCSF JSON | Structured security findings |
| Compliance CSV/OCSF | Framework-oriented assessment exports |

The primary CSV report was imported using a semicolon delimiter.

### Findings Aggregation

Failed records were grouped using the following fields:

- AWS service.
- Check ID.
- Check title.
- Severity.

The sanitized public findings register contains only:

- Service.
- CheckId.
- CheckTitle.
- Severity.
- FailedResources.

Resource names, account identifiers, ARNs, IAM usernames, and other resource-specific identifiers are excluded from the public register.

## 6. Assessment Permissions and Safety

The assessment was conducted without enabling Prowler remediation or external report upload capabilities.

The following features were not used:

- Prowler fixer.
- Security Hub integration.
- Cloud report push/upload.
- Secret validation that sends discovered secrets to external services.

AWS Config and Security Hub were not enabled as prerequisites for the initial assessment.

No AWS configuration changes were made as part of the scan or the documented live validation.

## 7. Evidence Integrity

Raw Prowler reports are retained locally and excluded from Git through the portfolio `.gitignore`.

The IAM trust policy file is also excluded from version control.

Public evidence is generated from aggregate fields only.

Before publication, the evidence directory must be reviewed for:

- Account identifiers.
- Resource identifiers.
- IAM identities.
- ARNs.
- IP addresses and DNS names.
- Credentials and secrets.
- Sensitive configuration values.

## 8. Design Limitations

- Assessment coverage is limited to the selected Region and the permissions available to the assumed role.
- A read-only assessment does not verify whether a recommended remediation will work.
- Some findings require service-specific and business-context review.
- AWS managed policy contents can change over time.
- Prowler results are a point-in-time snapshot.
- The Docker process returned a non-zero exit code despite scan completion and report generation. The root cause remains unresolved.