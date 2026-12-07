# Project 05 — Screenshots Evidence

## 1. Purpose

This directory contains visual evidence for Project 05 — Secure Logging and Centralized Visibility.

Screenshots supplement CLI evidence by showing relevant AWS Console configurations, service status, security controls, and monitoring results.

Screenshots must represent actual AWS resources and genuine test results.

Do not use mockups or illustrative screenshots as proof of deployment.

**Current status:** Screenshot collection for the deployed archive architecture is deferred pending target-account activation and infrastructure deployment.

---

## 2. Screenshot Collection Principles

Follow these principles when collecting screenshots:

1. Capture genuine AWS Console pages.
2. Ensure the relevant resource name and configuration are visible.
3. Include account and region context when appropriate.
4. Capture successful test results only after actual execution.
5. Avoid unnecessary personal or account information.
6. Redact sensitive values before publication.
7. Keep screenshots organized by evidence category.
8. Use consistent filenames.

A screenshot should demonstrate a specific security control or validation result.

---

## 3. Recommended Directory Structure

Use the following structure as screenshots become available:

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

Create folders when there are actual screenshots to store. Empty folders are not required.

---

## 4. Organizations Evidence

Recommended screenshots:

- AWS Organizations overview.
- Management account and member account listing.
- Target archive account details.
- Organization structure.

Purpose:

Demonstrate the account separation between the source management account and the target archive account.

Do not expose unnecessary account details in publicly shared screenshots.

**Status:** Initial organization discovery completed through CLI. Screenshots pending.

---

## 5. IAM Evidence

Recommended screenshots:

- Source deployment operator role.
- Archive deployment role.
- Archive reader role.
- Config recorder role.
- Role trust relationships.
- Attached permissions.
- Successful cross-account role assumption.

Purpose:

Demonstrate role separation, least-privilege access, and cross-account trust configuration.

Do not expose ExternalId values, access keys, session tokens, or sensitive policy information.

**Status:** Role templates prepared locally. AWS role deployment screenshots pending.

---

## 6. S3 Archive Evidence

Recommended screenshots:

- Archive bucket overview.
- S3 Block Public Access settings.
- Bucket ownership controls.
- Bucket Versioning.
- Object Lock configuration.
- Default retention settings.
- Bucket encryption.
- Bucket policy.

Purpose:

Demonstrate that the archive is private, versioned, encrypted, and protected by retention controls.

For Object Lock, show:

- Enabled status.
- GOVERNANCE mode.
- 30-day default retention.

Do not claim these settings are active until the bucket has been deployed and verified.

**Status:** Terraform configuration prepared. AWS Console screenshots pending.

---

## 7. KMS Evidence

Recommended screenshots:

- Customer-managed KMS key.
- Key alias.
- Key rotation status.
- Key policy.
- Key description and enabled status.

Purpose:

Demonstrate encryption key management and access restrictions.

Do not expose sensitive key policy details that could weaken security.

**Status:** Terraform configuration prepared. KMS deployment screenshots pending.

---

## 8. CloudTrail Evidence

Recommended screenshots:

- CloudTrail trail configuration.
- Organization trail settings.
- Management event selectors.
- S3 destination.
- Log file validation setting.
- Trail logging status.
- Delivered log objects.
- Digest files and validation results.

Purpose:

Demonstrate centralized AWS activity logging and log integrity validation.

A configured trail does not by itself prove successful delivery. Capture delivery status and actual archive objects separately.

**Status:** No Project 05 CloudTrail trail deployed. Screenshots pending.

---

## 9. AWS Config Evidence

Recommended screenshots:

- Configuration recorder.
- Recorder status.
- Delivery channel.
- Recording configuration.
- Configuration history.
- Delivered configuration files.

Purpose:

Demonstrate resource configuration monitoring and centralized delivery.

**Status:** No Project 05 Config recorder deployed. Screenshots pending.

---

## 10. VPC Flow Logs Evidence

Recommended screenshots:

- Existing source VPC Flow Logs inventory.
- New centralized destination after deployment.
- Delivery status.
- S3 log object structure.
- Existing CloudWatch destination remaining operational.

Purpose:

Demonstrate network traffic logging and centralized collection without accidentally disrupting existing Flow Logs.

The existing source-account Flow Logs must remain intact during preparation.

**Status:** Existing Flow Logs discovered through CLI. Centralized archive destination screenshots pending.

---

## 11. CloudWatch and SNS Evidence

Recommended screenshots:

- CloudWatch dashboard, if created.
- Security metric filters.
- CloudWatch alarms.
- Alarm state.
- SNS topic.
- Confirmed SNS subscription.
- Received test notification.

Purpose:

Demonstrate detection, alerting, and notification delivery.

An alarm configuration screenshot alone does not prove that an event was detected or that a notification was delivered.

Capture controlled test results separately.

**Status:** Monitoring architecture documented. Project 05 alarms and SNS topic not deployed.

---

## 12. Security Validation Evidence

Recommended screenshots:

- Unauthorized archive access denied.
- Unauthorized deletion denied.
- Object Lock retention verification.
- KMS access denial.
- Successful authorized archive read.
- Cross-account access verification.
- CloudTrail log file integrity validation.
- CloudWatch alarm triggered by a controlled event.

Purpose:

Demonstrate that security controls operate as expected.

Use dedicated test identities and disposable test objects.

Do not perform destructive tests against real archived security evidence.

**Status:** Deployment-dependent validation screenshots pending.

---

## 13. Screenshot Naming Convention

Use descriptive filenames with a numerical prefix.

Examples:

```text
01-organizations-overview.png
02-iam-deployment-role.png
03-iam-cross-account-trust.png
04-s3-block-public-access.png
05-s3-object-lock-retention.png
06-s3-encryption.png
07-kms-key-rotation.png
08-cloudtrail-trail-status.png
09-config-recorder-status.png
10-flow-logs-delivery.png
11-cloudwatch-security-alarms.png
12-sns-notification-test.png
13-unauthorized-access-denied.png
14-cloudtrail-integrity-validation.png
```

The filename should describe what the screenshot proves.

Do not use filenames such as `image1.png`, `screenshot-final.png`, or `test.png`.

---

## 14. Screenshot Quality Requirements

Before committing a screenshot, verify:

- Text is readable.
- The relevant resource name is visible.
- The relevant configuration is visible.
- The AWS service and region are identifiable where applicable.
- No error or warning is cropped out if it is relevant to the result.
- No sensitive information is exposed.
- The screenshot supports a specific documented claim.

Avoid excessive screenshots that show the same information repeatedly.

---

## 15. Sensitive Information and Redaction

Before publishing screenshots, inspect for:

- Access keys.
- Secret access keys.
- Session tokens.
- Passwords.
- ExternalId values.
- Private keys.
- Sensitive KMS policy information.
- Personal email addresses.
- Confidential log contents.
- Unnecessary account information.

Redact sensitive values without obscuring the evidence being demonstrated.

Never publish AWS credentials or private cryptographic material.

---

## 16. Current Screenshot Status

| Evidence category | Status |
|---|---|
| Organizations | CLI discovery completed; screenshots pending |
| IAM roles | Templates prepared; screenshots pending |
| S3 archive | Terraform prepared; screenshots pending |
| KMS | Terraform prepared; screenshots pending |
| CloudTrail | Deployment pending |
| AWS Config | Deployment pending |
| VPC Flow Logs | Existing resources discovered; centralized destination pending |
| CloudWatch | Deployment pending |
| SNS | Deployment pending |
| Security validation | Testing pending |

---

## 17. Completion Criteria

Screenshot evidence collection will be considered complete when:

- Required screenshots have been captured.
- Each screenshot demonstrates a specific configuration or test.
- Filenames follow the naming convention.
- Screenshots are organized into appropriate categories.
- Sensitive information is redacted.
- Screenshots agree with the CLI evidence.
- No planned or blocked feature is represented as deployed.
- All evidence is reviewed before GitHub publication.

**Current status:** Screenshot evidence structure and collection standards documented. Deployment-dependent screenshots remain pending.