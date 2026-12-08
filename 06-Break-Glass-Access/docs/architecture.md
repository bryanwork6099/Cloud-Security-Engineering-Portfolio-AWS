# Project 06 — Break-Glass Access and Emergency Controls

## 1. Project Overview

This project implements a controlled AWS emergency-access architecture designed to provide temporary elevated access while maintaining strong identity verification, centralized audit logging, security monitoring, and notification capabilities.

The solution uses an existing authorized IAM identity protected by multi-factor authentication (MFA). A dedicated emergency IAM role provides temporary administrative permissions through AWS Security Token Service (STS).

AWS CloudTrail records management activity across AWS Regions. CloudTrail delivers audit records to a dedicated Amazon S3 bucket and Amazon CloudWatch Logs. CloudWatch metric filters identify selected security events, and CloudWatch alarms publish notifications through Amazon Simple Notification Service (SNS).

## 2. Architecture Diagram

```mermaid
flowchart TD
    USER["Authorized IAM User"]
    MFA["Registered MFA Device"]
    STS["AWS STS"]
    ROLE["Break-Glass Emergency Role"]

    CT["AWS CloudTrail"]
    S3["S3 Audit Bucket"]
    CWL["CloudWatch Logs"]
    MF["CloudWatch Metric Filters"]
    ALARM["CloudWatch Alarms"]
    SNS["Amazon SNS"]
    EMAIL["Confirmed Email Subscriber"]

    USER --> MFA
    USER -->|"AssumeRole with MFA"| STS
    MFA -.->|"MFA verification"| STS
    STS --> ROLE

    CT -->|"Audit logs and digest files"| S3
    CT -->|"Management events"| CWL
    CWL --> MF
    MF --> ALARM
    ALARM --> SNS
    SNS --> EMAIL
```

## 3. Identity and Emergency Access

### 3.1 Existing IAM Identity

The architecture uses an existing authorized IAM user rather than creating additional IAM identities.

The designated IAM user has a registered MFA device. MFA provides an additional authentication requirement before the user can assume the emergency role.

### 3.2 Dedicated Emergency IAM Role

The project provisions a dedicated IAM role:

`Project06-BreakGlass-Emergency-Role`

The role has the following configuration:

| Setting | Configuration |
|---|---|
| Role name | `Project06-BreakGlass-Emergency-Role` |
| Trusted principal | Designated IAM user in the project AWS account |
| Trust condition | `aws:MultiFactorAuthPresent = true` |
| Maximum session duration | 3,600 seconds |
| Permission policy | AWS managed `AdministratorAccess` |

The trust policy requires MFA authentication for role assumption.

The role provides broad administrative permissions and is intended exclusively for emergency operations. MFA enforcement, restricted trust, short session duration, and audit monitoring are important compensating controls.

### 3.3 Temporary Session Management

The authorized user assumes the emergency role through AWS STS.

STS issues temporary credentials for the assumed-role session. The maximum session duration is one hour, reducing the lifetime of emergency administrative credentials.

The role trust policy denies assumption requests that do not satisfy the MFA condition.

## 4. Centralized Audit Logging

### 4.1 AWS CloudTrail

The project deploys a dedicated CloudTrail trail named:

`project06-breakglass-trail`

The trail is configured with:

- Multi-Region event collection.
- Global service event collection.
- Read and write management event logging.
- Log file integrity validation.
- Amazon S3 audit log delivery.
- Amazon CloudWatch Logs integration.

The trail records management events across the configured AWS account and Regions.

S3 data events are not enabled in this implementation.

### 4.2 Amazon S3 Audit Storage

CloudTrail delivers audit log files and digest files to a dedicated S3 bucket:

`project06-breakglass-audit-<AWS_ACCOUNT_ID>`

The bucket implements the following security controls:

- S3 Block Public Access enabled.
- Server-side encryption using SSE-S3 (AES-256).
- Bucket versioning enabled.
- Restricted bucket policy for CloudTrail delivery.
- Source ARN and source account conditions on CloudTrail service access.

The bucket policy limits CloudTrail write access to the designated trail and account.

### 4.3 Amazon CloudWatch Logs

CloudTrail also delivers management events to:

`/aws/cloudtrail/project06-breakglass`

The log group has a retention period of 90 days.

A dedicated IAM delivery role grants CloudTrail the permissions required to create log streams and publish log events.

## 5. Security Event Detection

CloudWatch Logs metric filters identify selected security-relevant management events.

The metric namespace is:

`Project06/BreakGlass`

### 5.1 IAM Policy Changes

The IAM policy change filter detects selected events involving:

- Managed policy creation and deletion.
- Managed policy version creation and default-version changes.
- IAM user and role policy attachment and detachment.
- Inline user and role policy creation, update, and deletion.

The filter covers the explicitly configured event list and does not represent comprehensive detection of every possible IAM security change.

### 5.2 Console Login Failures

The console login filter identifies failed AWS Console authentication events recorded as `ConsoleLogin` failures.

This provides visibility into unsuccessful console authentication attempts.

### 5.3 CloudTrail Configuration Changes

The CloudTrail configuration filter detects selected events involving:

- Trail creation.
- Trail updates.
- Trail deletion.
- Starting and stopping logging.
- Event selector changes.

This helps identify modifications that could affect the account's audit logging configuration.

## 6. CloudWatch Alarms and Notifications

The project deploys three CloudWatch alarms:

| Alarm | Metric |
|---|---|
| `Project06-IAM-Policy-Changes` | `IAMPolicyChanges` |
| `Project06-Console-Login-Failures` | `ConsoleLoginFailures` |
| `Project06-CloudTrail-Configuration-Changes` | `CloudTrailConfigurationChanges` |

Alarm configuration:

| Setting | Value |
|---|---|
| Metric namespace | `Project06/BreakGlass` |
| Statistic | Sum |
| Evaluation period | 300 seconds |
| Evaluation periods | 1 |
| Datapoints to alarm | 1 |
| Threshold | 1 |
| Comparison | Greater than or equal to threshold |
| Missing data | Not breaching |

When an alarm enters the ALARM state, its configured action publishes a notification to:

`Project06-BreakGlass-Alerts`

The SNS topic has a confirmed email subscription.

## 7. Infrastructure as Code

Terraform manages the project's infrastructure configuration.

The Terraform configuration covers:

- S3 audit bucket and security settings.
- CloudTrail trail and event selectors.
- CloudWatch Logs integration and retention.
- IAM emergency and delivery roles.
- IAM policy attachments.
- SNS topic.
- CloudWatch metric filters.
- CloudWatch alarms.

The deployed resources were imported into Terraform state to establish infrastructure management without recreating existing resources.

Terraform validation and a final drift review were performed after the import.

## 8. Security Design Principles

The architecture applies the following security principles:

1. **Least privilege for identity trust:** The emergency role trusts only the designated IAM principal.
2. **Strong authentication:** MFA is required for emergency role assumption.
3. **Temporary elevated access:** STS credentials have a maximum one-hour session duration.
4. **Centralized auditing:** CloudTrail records management events across Regions.
5. **Audit integrity:** CloudTrail log file validation is enabled.
6. **Protected storage:** S3 public access is blocked and audit objects are encrypted.
7. **Security monitoring:** CloudWatch metric filters and alarms identify selected security events.
8. **Timely notification:** SNS distributes alarm notifications to a confirmed email subscriber.
9. **Infrastructure consistency:** Terraform provides configuration validation and drift detection.

## 9. Scope and Limitations

The implementation focuses on emergency IAM access, management-event auditing, selected security-event detection, and email notification.

The following capabilities are outside the implemented scope:

- Root-account activity alarms.
- Security group change alarms.
- S3 data-event monitoring.
- Comprehensive detection of every IAM configuration change.
- Automated incident remediation.
- Automatic termination or revocation of active emergency sessions.

These exclusions define the monitoring boundaries of the solution and prevent claims beyond the deployed controls.

## 10. Conclusion

The Break-Glass Access and Emergency Controls project demonstrates how AWS IAM, MFA, STS, CloudTrail, S3, CloudWatch, SNS, and Terraform can work together to provide controlled emergency administrative access with centralized auditing and security-event notification.

The architecture emphasizes authenticated emergency access, temporary privileged sessions, protected audit records, and monitoring of selected security-sensitive activities.