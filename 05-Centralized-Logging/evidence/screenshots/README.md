# Project 05 - Screenshot Evidence

## 1. Purpose

This directory contains visual evidence for Project 05 - Secure Logging and Centralized Visibility.

Screenshots supplement command-line evidence by showing relevant AWS account configuration, service settings, security controls, and test results.

Every screenshot must represent a genuine AWS Management Console page or an actual local validation result.

Do not use mockups, fabricated console screens, or illustrative diagrams as proof of deployment.

## 2. Screenshot Collection Principles

Follow these principles when collecting screenshots:

1. Capture genuine AWS Management Console pages or actual terminal output.
2. Ensure the relevant service, resource, and configuration are visible.
3. Include account and region context where appropriate.
4. Capture test results only after the corresponding test has been executed.
5. Preserve relevant error messages and unsuccessful results.
6. Avoid exposing unnecessary personal or account information.
7. Redact sensitive values before publication.
8. Use descriptive and consistent filenames.
9. Ensure screenshots agree with the corresponding CLI evidence.
10. Do not use screenshots of unrelated infrastructure as evidence for Project 05.

A screenshot should demonstrate a specific configuration, discovery result, or security test.

## 3. Directory Structure

Organize screenshots by evidence category when actual captures are available.

```text
evidence/
└── screenshots/
    ├── README.md
    ├── 01-organizations/
    ├── 02-iam/
    ├── 03-s3-archive/
    ├── 04-kms/
    ├── 05-cloudtrail/
    ├── 06-aws-config/
    ├── 07-vpc-flow-logs/
    ├── 08-cloudwatch/
    └── 09-validation/
```

Create category directories when there are actual screenshots to store. Empty directories are not required.

## 4. Organizations Evidence

Relevant screenshots may include:

- AWS Organizations overview.
- Organization account inventory.
- Source account details.
- Target archive account details.
- Organization structure.

The CLI discovery evidence records:

- Organization ID: `<ORGANIZATION_ID>`
- Source account: `<SOURCE_ACCOUNT_ID>`
- Target account: `<ARCHIVE_ACCOUNT_ID>`
- Both accounts reported as `ACTIVE`.

Purpose:

Demonstrate the account separation used by the centralized logging architecture.

Review account names and identifiers before publishing screenshots.

## 5. IAM Evidence

Relevant screenshots may include:

- Source deployment operator role.
- Source security reader role.
- Archive deployment role.
- Archive reader role.
- Config recorder role.
- S3 replication role.
- Role trust relationships.
- Attached and inline permissions.
- Successful cross-account role assumption.
- Unauthorized operation denial.

Purpose:

Demonstrate role separation, least-privilege access, and cross-account trust configuration.

Local IAM JSON validation is documented separately in the CLI evidence. A screenshot of a local policy template must not be presented as proof that the policy has been deployed in AWS.

Never expose ExternalId values, access keys, session tokens, or credentials.

## 6. S3 Archive Evidence

Relevant screenshots may include:

- Archive bucket overview.
- S3 Block Public Access settings.
- Bucket ownership controls.
- Bucket Versioning.
- Object Lock configuration.
- Default retention settings.
- Bucket encryption.
- Bucket policy.
- Test object retention details.

Purpose:

Demonstrate archive storage protection, encryption, versioning, and retention controls.

The archive design specifies:

- S3 Block Public Access.
- Bucket-owner-enforced object ownership.
- Versioning.
- SSE-KMS encryption.
- Object Lock.
- 30-day default retention in GOVERNANCE mode.
- TLS-only bucket access policies.

These are architecture and configuration requirements. Screenshots of active AWS settings must be captured from the actual deployed bucket.

Do not claim a control is active based only on Terraform configuration.

## 7. KMS Evidence

Relevant screenshots may include:

- Customer-managed KMS key details.
- Key alias.
- Key enabled status.
- Automatic key rotation configuration.
- Key policy.
- Key usage and permissions.

Purpose:

Demonstrate encryption key management and access restrictions for source staging and archive storage.

Review key policies before publication. Do not expose sensitive policy details or private cryptographic material.

## 8. CloudTrail Evidence

Relevant screenshots may include:

- Project 05 organization trail configuration.
- Organization trail settings.
- Management event selectors.
- S3 archive destination.
- Log file validation configuration.
- Trail logging status.
- Delivered log objects.
- Digest files.
- Integrity validation results.

Purpose:

Demonstrate organization-wide AWS activity logging and log integrity validation.

The source-account CLI discovery in `ap-southeast-1` returned an empty CloudTrail trail inventory and an empty CloudTrail Lake event data store inventory.

These results describe the queried region and discovery time.

Project 05 evidence must relate only to its own dedicated logging architecture. Do not use, modify, or incorporate unrelated existing CloudTrail trails.

A trail configuration screenshot alone does not prove successful log delivery. Capture actual delivery status and archive objects separately.

## 9. AWS Config Evidence

Relevant screenshots may include:

- Configuration recorder configuration.
- Recorder status.
- Delivery channel.
- Resource recording configuration.
- Configuration history.
- Source staging bucket objects.
- Replicated archive objects.

Purpose:

Demonstrate AWS resource configuration monitoring and centralized delivery.

The source-account CLI discovery in `ap-southeast-1` returned empty results for configuration recorders, delivery channels, and recorder status.

The Project 05 architecture uses a source-account staging bucket followed by same-region cross-account S3 replication to the archive account.

Capture both source delivery and destination replication evidence when the actual resources are available.

## 10. VPC Flow Logs Evidence

Relevant screenshots may include:

- Existing source VPC Flow Logs inventory.
- Existing S3 destination.
- Existing CloudWatch Logs destination.
- Centralized archive destination configuration.
- Delivery status.
- S3 log object structure.
- Confirmation that existing destinations remain operational.

Purpose:

Demonstrate network traffic logging and centralized collection without disrupting existing logging destinations.

The source-account discovery identified two pre-existing Flow Logs:

| Flow Log ID | Destination | Observed status |
|---|---|---|
| `<EXISTING_FLOW_LOG_S3>` | Existing S3 destination | ACTIVE; delivery SUCCESS |
| `<EXISTING_FLOW_LOG_CLOUDWATCH>` | Existing CloudWatch Logs destination | ACTIVE; delivery SUCCESS |

These resources existed before Project 05 implementation. Their screenshots must not imply that Project 05 created or modified them.

Preserve both existing destinations when implementing additional centralized logging.

## 11. CloudWatch and SNS Evidence

Relevant screenshots may include:

- CloudWatch dashboard.
- Security metric filters.
- CloudWatch alarms.
- Alarm configuration.
- Alarm state transitions.
- SNS topic configuration.
- Confirmed SNS subscription.
- Received test notification.

Purpose:

Demonstrate security event monitoring, alerting, and notification delivery.

An alarm configuration screenshot does not prove that an event was detected or that a notification was delivered.

Capture controlled test results and notification evidence separately.

## 12. Security Validation Evidence

Relevant screenshots may include:

- Unauthorized archive access denied.
- Unauthorized deletion denied.
- Object Lock retention verification.
- KMS access denial.
- Successful authorized archive read.
- Cross-account access verification.
- CloudTrail log file integrity validation.
- Controlled CloudWatch alarm transition.
- SNS notification delivery.

Purpose:

Demonstrate that deployed security controls operate as expected.

Use dedicated test identities and disposable test objects.

Do not perform destructive tests against actual archived security evidence.

Record the command, identity, account, region, timestamp, expected result, and actual result in the corresponding CLI evidence.

## 13. Screenshot Naming Convention

Use descriptive filenames with a numerical prefix.

Examples:

```text
01-organizations-overview.png
02-organizations-account-inventory.png
03-iam-deployment-role.png
04-iam-cross-account-trust.png
05-s3-block-public-access.png
06-s3-object-lock-retention.png
07-s3-encryption.png
08-kms-key-rotation.png
09-cloudtrail-trail-configuration.png
10-cloudtrail-delivery-validation.png
11-config-recorder-configuration.png
12-config-replication-validation.png
13-existing-flow-logs-inventory.png
14-centralized-flow-logs-delivery.png
15-cloudwatch-security-alarms.png
16-sns-notification-test.png
17-unauthorized-access-denied.png
18-cloudtrail-integrity-validation.png
```

Use filenames that accurately describe what the screenshot demonstrates.

Do not use generic names such as `image1.png`, `screenshot-final.png`, or `test.png`.

## 14. Screenshot Quality Requirements

Before retaining a screenshot, verify:

- Text is readable.
- The relevant service and resource are identifiable.
- The relevant configuration or test result is visible.
- The AWS account and region are identifiable where appropriate.
- Relevant error messages have not been cropped out.
- Sensitive information is not exposed.
- The screenshot supports a specific documented claim.
- The screenshot does not contradict the CLI evidence.

Avoid multiple screenshots that show the same information without adding evidence value.

## 15. Sensitive Information and Redaction

Before publishing screenshots, inspect for:

- AWS access keys.
- Secret access keys.
- Session tokens.
- Passwords.
- ExternalId values.
- Private keys.
- Certificates containing private material.
- Sensitive KMS policy information.
- Personal email addresses.
- Confidential log contents.
- Unnecessary account and resource information.

Redact sensitive values without obscuring the security control being demonstrated.

Never publish AWS credentials or private cryptographic material.

Do not include unrelated CloudTrail trail information or unrelated account resources.

## 16. Evidence Consistency

Screenshot evidence and CLI evidence must describe the same observed environment and test results.

Use the following distinctions:

- Local Terraform validation demonstrates configuration syntax and formatting.
- IAM JSON validation demonstrates local JSON syntax and encoding.
- AWS discovery screenshots demonstrate the AWS environment observed during capture.
- Resource configuration screenshots demonstrate actual deployed settings.
- Delivery screenshots demonstrate observed delivery results.
- Security test screenshots demonstrate actual test outcomes.

A local configuration file is not proof of deployment. A resource inventory is not proof of successful log delivery. A configured security control is not proof that its runtime behavior has been tested.

## 17. Publication Review

Before publishing screenshots to GitHub:

1. Confirm every screenshot is genuine.
2. Confirm the filename describes the actual content.
3. Verify that the screenshot supports the corresponding documentation.
4. Compare relevant screenshots with CLI output.
5. Review account identifiers and resource details.
6. Redact sensitive information.
7. Exclude unrelated infrastructure and CloudTrail information.
8. Confirm no credentials, secrets, or private cryptographic material are present.
9. Run `git diff --check` before staging files.

Only publish screenshots that provide genuine, relevant evidence for Project 05.