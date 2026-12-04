# CLI Evidence — Cloud Security Audit

## 1. Purpose

This directory contains sanitized command-line evidence from the AWS Cloud Security Audit project.

The evidence demonstrates:

- Prowler assessment execution.
- Aggregate security findings.
- Findings grouped by service, check, and severity.
- Independent AWS CLI validation of selected security controls.

## 2. Evidence Structure

```text
evidence/
└── cli/
    ├── README.md
    └── run-20261204-154726/
        ├── audit-summary.json
        └── sanitized-findings-register.csv
```

## 3. Assessment Summary

The initial assessment used Prowler 5.53.0 against the selected AWS Region.

| Metric | Result |
|---|---:|
| Checks executed | 677 |
| CSV records | 3,110 |
| PASS | 2,305 |
| FAIL | 799 |
| MANUAL | 6 |
| Failed check groups | 146 |

### Failed Findings by Severity

| Severity | Count |
|---|---:|
| Critical | 3 |
| High | 336 |
| Medium | 284 |
| Low | 176 |

## 4. Evidence Files

### audit-summary.json

Contains aggregate assessment metadata, including:

- Project name.
- Assessment date.
- Prowler version.
- Selected Region.
- Number of checks.
- Assessment status counts.
- Failed findings by severity.
- Number of distinct failed check groups.
- Raw report publication status.
- Remediation status.

### sanitized-findings-register.csv

Contains aggregated failed findings grouped by:

- AWS service.
- Check ID.
- Check title.
- Severity.

The `FailedResources` column represents the number of failed records in each group. It does not expose individual resource identifiers.

## 5. Independent Validation

Selected configuration findings were also validated using AWS CLI.

The validation report documents the commands and observations for:

- EBS default encryption.
- GuardDuty detector availability.
- CloudTrail trail availability.
- Network ACL ingress configuration.
- Account-level IMDSv2 defaults.
- Existing EC2 instance metadata settings.

Refer to:

`docs/validation-report.md`

## 6. Data Sanitization

The published evidence intentionally excludes:

- AWS account identifiers.
- Individual resource identifiers.
- Resource names.
- IAM usernames.
- ARNs.
- Account email addresses.
- Access keys and session tokens.
- Passwords and private keys.
- Raw Prowler reports.

Raw assessment files remain local and are excluded from Git.

## 7. Evidence Limitations

- The evidence represents a point-in-time assessment.
- Assessment coverage is limited to the selected Region.
- The aggregate register does not contain individual resource-level remediation details.
- Some findings require additional manual validation.
- Prowler completion was reported, but the Docker process returned a non-zero exit code. The root cause remains unresolved.

## 8. Reproduction

Refer to:

`docs/operational-runbook.md`

The runbook contains the PowerShell and AWS CLI procedures for reproducing the assessment and validating selected findings.