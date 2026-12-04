# Screenshot Evidence — Cloud Security Audit

## Purpose

This directory is reserved for selected screenshots that visually demonstrate the AWS Cloud Security Audit project.

Screenshots supplement the command-line evidence and technical documentation. They are not a replacement for verifiable assessment results.

## Recommended Screenshots

| Screenshot | What It Demonstrates |
|---|---|
| Prowler execution | Prowler assessment completion |
| Prowler HTML report | Human-readable assessment results |
| AWS IAM role | Dedicated audit role configuration |
| AWS CLI identity | Successful assumption of the audit role |
| Docker execution | Prowler running in a container |
| Findings summary | Aggregate security assessment results |

## Screenshot Security Requirements

Before adding screenshots:

- Redact AWS account IDs.
- Redact IAM usernames and resource identifiers.
- Redact ARNs, IP addresses, and DNS names where sensitive.
- Never expose access keys, session tokens, passwords, or private keys.
- Do not include raw resource-level findings without sanitization.

## Evidence Policy

Screenshots are supplementary portfolio evidence.

Sanitized CSV and JSON files in `evidence/cli/` remain the primary structured evidence for this assessment.