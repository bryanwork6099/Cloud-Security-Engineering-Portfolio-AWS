# Project 06 — Screenshot Evidence

This directory contains 13 screenshots documenting the AWS Break-Glass Access and Emergency Controls implementation.

The screenshots provide visual evidence of the deployed IAM emergency-access configuration, MFA enforcement, CloudTrail auditing, S3 audit storage, CloudWatch monitoring, and SNS notification setup.

## Screenshot Inventory

| Filename | Description |
|---|---|
| `01-emergency-iam-role.png` | Dedicated emergency IAM role and role configuration. |
| `02-emergency-role-trust-relationship.png` | Emergency role trust policy requiring MFA for role assumption. |
| `03-emergency-role-permissions.png` | AdministratorAccess policy attached to the emergency role. |
| `04-cloudtrail-multi-region-trail.png` | Multi-Region CloudTrail trail configuration and logging settings. |
| `05-s3-audit-bucket-security.png` | S3 audit bucket security configuration, including public access blocking, encryption, and versioning. |
| `06-cloudwatch-log-group-retention.png` | CloudWatch Logs group and 90-day retention configuration. |
| `07-cloudwatch-metric-filters-01.png` | CloudWatch metric filter configuration for selected security events. |
| `07-cloudwatch-metric-filters-02.png` | Additional CloudWatch metric filter configuration. |
| `08a-cloudwatch-cloudtrail-configuration-changes.png` | CloudTrail configuration changes alarm. |
| `08b-cloudwatch-console-login-failures.png` | Failed console authentication alarm. |
| `08c-cloudwatch-iam-policy-changes.png` | IAM policy changes alarm configuration. |
| `09-sns-alert-topic.png` | SNS alert topic and confirmed email subscription configuration. |
| `10-iam-user-mfa-enabled.png` | MFA device enabled for the designated existing IAM identity. |

## Evidence Categories

### Emergency Access and IAM

- Dedicated break-glass emergency role.
- MFA-required trust relationship.
- AdministratorAccess permissions.
- Existing IAM identity MFA configuration.

### Audit Logging and Storage

- Multi-Region CloudTrail configuration.
- Protected S3 audit bucket.
- CloudWatch Logs retention configuration.

### Security Monitoring and Notifications

- CloudWatch metric filters.
- CloudWatch security alarms.
- SNS topic and confirmed email subscription.

## Security and Redaction

Screenshots are reviewed and redacted before publication.

The published images must not expose:

- AWS account identifiers.
- Personal IAM usernames or email addresses.
- MFA QR codes, setup keys, or one-time passwords.
- Access keys, secret keys, or session credentials.
- Other sensitive account or configuration information.

Original unredacted screenshots and sensitive local evidence must remain outside the public repository.

## Related Documentation

- [Project Overview](../../README.md)
- [Architecture](../../docs/architecture.md)
- [Implementation](../../docs/implementation.md)
- [Security Validation](../../docs/security-validation.md)
- [Cost and Operations](../../docs/cost-and-operations.md)
- [CLI Evidence](../cli/README.md)

## Notes

These screenshots supplement the sanitized AWS CLI evidence available in the sibling `cli/` directory.

They provide visual configuration evidence and should be considered alongside the CLI validation outputs and project documentation.
