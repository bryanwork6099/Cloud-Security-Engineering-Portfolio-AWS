# Project 05 — Monitoring and Alerting

## 1. Purpose

This document describes the monitoring and alerting architecture for Project 05 — Secure Logging and Centralized Visibility.

The objective is to detect failures in centralized log collection, suspicious access to archived logs, and security-relevant changes to logging infrastructure.

The monitoring architecture uses Amazon CloudWatch, AWS CloudTrail, Amazon S3, AWS Config, and Amazon SNS to provide operational visibility and security event notifications.

Monitoring covers both service health and security activity across the source and archive accounts.

## 2. Monitoring Objectives

The monitoring strategy provides the following capabilities:

1. Detect failures in log delivery.
2. Detect unauthorized access attempts against the archive.
3. Identify attempts to delete or modify archived evidence.
4. Monitor changes to logging infrastructure.
5. Detect changes to IAM permissions and archive policies.
6. Provide operational visibility into CloudTrail, AWS Config, and VPC Flow Logs.
7. Notify the responsible security operator when important events occur.
8. Preserve monitoring evidence for investigation.

## 3. Monitoring Architecture

The monitoring architecture centralizes operational and security events through CloudWatch, with Amazon SNS providing alert notifications.

```mermaid
flowchart TD
    A[CloudTrail Events] --> D[CloudWatch]
    B[S3 Archive Activity] --> D
    C[AWS Config Activity] --> D
    E[Log Delivery Status] --> D
    D --> F[Metric Filters and Metrics]
    F --> G[CloudWatch Alarms]
    G --> H[Amazon SNS]
    H --> I[Security Operator]
```

CloudTrail records account activity and security-relevant API operations. S3 archive activity and AWS Config events provide additional visibility into data access, configuration changes, and resource state.

CloudWatch processes relevant log events and service metrics. Metric filters and alarms identify conditions requiring investigation. SNS distributes notifications to the designated security operator.

## 4. CloudWatch Monitoring

Amazon CloudWatch provides centralized metrics, logs, alarms, and operational visibility.

The monitoring architecture covers the following areas:

| Monitoring area | Objective |
|---|---|
| CloudTrail | Detect trail configuration changes and delivery issues |
| S3 archive | Detect access and deletion-related activity |
| AWS Config | Monitor recorder and delivery-channel health |
| VPC Flow Logs | Monitor delivery and network traffic visibility |
| IAM | Detect changes to security-sensitive roles and policies |
| KMS | Monitor key administration and usage events |
| SNS | Provide alert delivery and notification visibility |

### 4.1 CloudTrail Management Events

CloudTrail management events provide visibility into changes affecting the logging environment.

Important operations include:

- Changes to CloudTrail trails.
- Changes to S3 bucket policies.
- Changes to S3 bucket encryption.
- Changes to Object Lock configuration.
- Changes to KMS key policies.
- IAM role and policy modifications.
- Changes to AWS Config recorders.
- Changes to VPC Flow Logs.

These events support security monitoring, configuration auditing, and incident investigation.

## 5. Security Metrics

The monitoring architecture uses security and operational metrics to identify important events.

| Metric | Purpose |
|---|---|
| `LogDeliveryFailures` | Identify failed log delivery |
| `UnauthorizedArchiveAccess` | Identify denied archive access |
| `ArchiveDeletionAttempts` | Identify attempts to delete archived evidence |
| `ObjectLockConfigurationChanges` | Identify retention configuration changes |
| `KMSKeyAdministrationChanges` | Identify sensitive KMS changes |
| `CloudTrailConfigurationChanges` | Identify trail configuration changes |
| `ConfigRecorderFailures` | Identify AWS Config recording problems |

Metrics can be generated through CloudWatch metric filters, service metrics, or event-driven processing, depending on the event source.

These names represent the Project 05 monitoring metric definitions rather than universal AWS-managed metric names.

## 6. CloudWatch Alarms

CloudWatch alarms monitor selected security and operational metrics and identify conditions requiring investigation.

### 6.1 Alarm Inventory

| Alarm | Detection objective | Severity |
|---|---|---|
| `Project05-LogDeliveryFailures` | Detect log delivery failures | High |
| `Project05-UnauthorizedArchiveAccess` | Detect unauthorized archive access | High |
| `Project05-ArchiveDeletionAttempts` | Detect deletion attempts | Critical |
| `Project05-ObjectLockChanges` | Detect changes to Object Lock configuration | Critical |
| `Project05-KMSKeyChanges` | Detect sensitive KMS key changes | High |
| `Project05-CloudTrailChanges` | Detect CloudTrail configuration changes | High |
| `Project05-ConfigRecorderFailures` | Detect AWS Config recorder failures | Medium |

Alarm thresholds are selected according to the nature of each event and expected service behavior.

For event-based security metrics, a threshold of one occurrence is appropriate for high-risk administrative actions where immediate investigation is required.

Operational delivery metrics use evaluation periods and thresholds that account for normal service behavior and reduce unnecessary notifications.

### 6.2 Alarm Configuration

Each alarm defines:

- Metric namespace.
- Metric name.
- Dimensions.
- Evaluation period.
- Datapoints to alarm.
- Threshold.
- Comparison operator.
- Missing-data treatment.
- Alarm actions.
- Description and severity.

Alarm actions connect relevant CloudWatch alarms to the designated SNS notification topic.

## 7. Event-Based Detection

Some security events are best detected through CloudTrail event monitoring rather than periodic metric polling.

Event-based detection provides visibility into sensitive administrative operations and changes to protected resources.

### 7.1 S3 Archive Events

The monitoring architecture covers relevant S3 operations, including:

- `DeleteObject`
- `DeleteObjects`
- `PutBucketPolicy`
- `PutBucketEncryption`
- `PutBucketVersioning`
- `PutBucketObjectLockConfiguration`
- `PutObjectRetention`
- `PutObjectLegalHold`

These operations can indicate attempts to modify archive configuration, change retention controls, or delete stored evidence.

S3 object-level data events must be enabled in CloudTrail when object-level API activity needs to be recorded.

CloudTrail management event logging alone does not provide complete object-level access visibility.

### 7.2 KMS Events

Security-sensitive KMS operations include:

- `DisableKey`
- `ScheduleKeyDeletion`
- `PutKeyPolicy`
- `DisableKeyRotation`
- `CreateGrant`
- `RevokeGrant`

These events can affect the availability and confidentiality of archived logs.

Monitoring these operations helps identify unauthorized key administration and changes to encryption controls.

### 7.3 IAM Events

IAM monitoring covers changes involving:

- Archive deployment role.
- Archive reader role.
- Config recorder role.
- Deployment operator role.
- Role trust policies.
- Attached and inline permissions.

Unexpected permission expansion, trust-policy modifications, and changes to sensitive role permissions require investigation.

## 8. AWS Config Monitoring

AWS Config provides resource configuration history and compliance visibility.

The monitoring architecture uses AWS Config to record supported resource types in the source account.

Monitoring objectives include:

- Detect changes to relevant AWS resources.
- Maintain resource configuration history.
- Support security investigations.
- Identify configuration drift.
- Provide evidence of infrastructure changes.

Recorder health and delivery-channel status are important operational indicators.

AWS Config delivery is monitored alongside the source staging bucket and the S3 replication path to the archive account.

## 9. S3 Archive Monitoring

The archive bucket is a high-value security resource. Monitoring covers both object-level activity and bucket configuration changes.

| Event | Security significance |
|---|---|
| `GetObject` | Archive data access |
| `PutObject` | New archive data delivery |
| `DeleteObject` | Potential evidence deletion |
| `PutBucketPolicy` | Access-control modification |
| `PutBucketEncryption` | Encryption configuration modification |
| `PutBucketVersioning` | Versioning configuration modification |
| `PutBucketObjectLockConfiguration` | Retention configuration modification |
| `PutObjectRetention` | Object retention modification |

S3 object-level data events provide visibility into object access and modification operations.

These events can incur additional CloudTrail charges. Event selectors should be scoped to the required archive resources and operations to balance security visibility and cost.

## 10. Amazon SNS Notifications

Amazon SNS provides alert delivery to the designated security operator.

### 10.1 Notification Flow

1. CloudWatch detects an alarm condition.
2. The alarm transitions to `ALARM`.
3. CloudWatch publishes a notification to an SNS topic.
4. SNS sends the notification to the subscribed endpoint.
5. The security operator reviews and investigates the event.

Email subscriptions require confirmation before notifications can be delivered.

### 10.2 Notification Content

Notifications include relevant information such as:

- Project identifier.
- Alarm name.
- Severity.
- Affected resource.
- Detection time.
- Metric or event details.
- Recommended initial response.
- Relevant CloudWatch dashboard or log group reference.

Credentials, access keys, and sensitive log contents must not be included in notification messages.

SNS topic publishing and subscription management are restricted to authorized principals.

## 11. Operational Response

When an alarm triggers, the security operator follows this response procedure:

1. Identify the alarm and severity.
2. Review the related CloudWatch metric.
3. Inspect the associated CloudTrail event.
4. Identify the principal and affected resource.
5. Determine whether the action was authorized.
6. Preserve relevant evidence.
7. Escalate confirmed suspicious activity.
8. Record the investigation and resolution.

For potential archive compromise, priority is given to preserving existing evidence and reviewing related IAM and KMS changes.

Suspicious resources should not be immediately deleted or modified before the evidence needed for investigation has been collected.

## 12. Monitoring Validation Procedures

The following AWS CLI procedures provide operational visibility into monitoring resources and support validation.

### 12.1 CloudWatch Alarm Inventory

```powershell
aws cloudwatch describe-alarms `
    --region ap-southeast-1
```

Verify that:

- Project 05 alarms are visible.
- Metric and threshold configurations match the monitoring design.
- Alarm actions reference the intended SNS topic.
- Alarm states and missing-data settings are appropriate.

### 12.2 SNS Topic and Subscription Inventory

List SNS topics:

```powershell
aws sns list-topics `
    --region ap-southeast-1
```

Inspect subscriptions:

```powershell
aws sns list-subscriptions `
    --region ap-southeast-1
```

Verify that:

- The intended notification topic is present.
- Authorized subscriptions are confirmed.
- No unintended recipients are configured.

### 12.3 CloudWatch Metric Filter Inventory

```powershell
aws logs describe-metric-filters `
    --region ap-southeast-1
```

Verify that:

- Required metric filters are present.
- Filter patterns match the intended event sources.
- Metric namespaces and names are correct.
- Metric transformations use the expected values and dimensions.

### 12.4 Controlled Security Event

Generate a controlled event using a dedicated test identity and a disposable test resource.

Verify that:

- The event is recorded.
- The expected metric is generated.
- The relevant alarm transitions as configured.
- SNS delivers the notification to the authorized endpoint.

Destructive testing must not be performed against protected archive evidence.

### 12.5 Log Delivery Health

Inspect CloudTrail and AWS Config service status and delivery information.

Verify that:

- CloudTrail logging is enabled.
- AWS Config recording is active.
- Delivery errors are identified and investigated.
- Expected log objects appear in the appropriate storage locations.
- AWS Config objects are replicated to the archive destination.

## 13. Monitoring Security Considerations

The monitoring environment follows these security principles:

- Restrict CloudWatch alarm modification permissions.
- Restrict SNS topic publishing and subscription management.
- Protect CloudTrail log groups and archive storage.
- Monitor changes to metric filters and alarm actions.
- Avoid exposing sensitive information in notification messages.
- Enable only necessary S3 data events to control cost.
- Keep security monitoring permissions separate from archive reader permissions.
- Review alarm thresholds to reduce false positives.
- Preserve investigation records outside the resource under investigation where practical.
- Monitor changes to IAM trust policies and KMS key policies.
- Protect monitoring configuration from unauthorized modification.

## 14. Security Outcomes

| Security area | Outcome |
|---|---|
| Log delivery monitoring | Identifies interruptions in centralized log collection |
| Archive access monitoring | Provides visibility into access attempts against protected logs |
| Retention monitoring | Detects changes to Object Lock and object retention settings |
| KMS monitoring | Identifies sensitive key administration operations |
| IAM monitoring | Detects changes to security-sensitive roles and permissions |
| CloudTrail monitoring | Provides visibility into account and logging configuration changes |
| AWS Config monitoring | Supports resource configuration history and drift detection |
| Alert notification | Delivers important security events to the responsible operator |
| Incident response | Provides an investigation workflow for reviewing and preserving evidence |

The monitoring and alerting architecture strengthens centralized logging by providing visibility into service health, administrative activity, archive access, and security-relevant configuration changes.