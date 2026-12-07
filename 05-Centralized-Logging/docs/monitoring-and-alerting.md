# Project 05 — Monitoring and Alerting

## 1. Purpose

This document defines the monitoring and alerting strategy for Project 05 — Secure Logging and Centralized Visibility.

The objective is to detect failures in centralized log collection, suspicious access to archived logs, and security-relevant changes to logging infrastructure.

The design uses Amazon CloudWatch, AWS CloudTrail, Amazon S3, AWS Config, and Amazon SNS.

**Implementation status:** Monitoring architecture and requirements are documented. Project 05 CloudWatch alarms, metric filters, and alert delivery have not yet been deployed.

---

## 2. Monitoring Objectives

The monitoring strategy aims to:

1. Detect failures in log delivery.
2. Detect unauthorized access attempts against the archive.
3. Identify attempts to delete or modify archived evidence.
4. Monitor changes to logging infrastructure.
5. Detect changes to IAM permissions and archive policies.
6. Provide operational visibility into CloudTrail, AWS Config, and VPC Flow Logs.
7. Notify the responsible security operator when important events occur.
8. Preserve monitoring evidence for investigation.

Monitoring must cover both service health and security activity.

---

## 3. Monitoring Architecture

The planned monitoring flow is:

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

The architecture is intended to centralize operational and security alerts.

CloudWatch metrics and alarms will be configured after the archive and source-side logging infrastructure are operational.

---

## 4. CloudWatch Monitoring

Amazon CloudWatch provides metrics, logs, alarms, and operational visibility.

The project will use CloudWatch to monitor important logging and archive events.

### 4.1 Planned Monitoring Areas

| Monitoring area | Objective |
|---|---|
| CloudTrail | Detect trail configuration and delivery issues |
| S3 archive | Detect access and deletion-related activity |
| AWS Config | Monitor recorder and delivery-channel health |
| VPC Flow Logs | Monitor delivery and traffic visibility |
| IAM | Detect changes to security-sensitive roles and policies |
| KMS | Monitor key administration and usage events |
| SNS | Verify alert delivery |

### 4.2 CloudTrail Management Events

CloudTrail management events are important for monitoring changes to the logging environment.

Examples include:

- Changes to CloudTrail trails.
- Changes to S3 bucket policies.
- Changes to S3 bucket encryption.
- Changes to Object Lock configuration.
- Changes to KMS key policies.
- IAM role and policy modifications.
- Changes to AWS Config recorders.
- Changes to VPC Flow Logs.

These events will support security monitoring and investigation.

---

## 5. Planned Security Metrics

The following metrics are proposed for Project 05.

| Metric | Purpose |
|---|---|
| LogDeliveryFailures | Identify failed log delivery |
| UnauthorizedArchiveAccess | Identify denied archive access |
| ArchiveDeletionAttempts | Identify attempts to delete archived evidence |
| ObjectLockConfigurationChanges | Identify retention configuration changes |
| KMSKeyAdministrationChanges | Identify sensitive KMS changes |
| CloudTrailConfigurationChanges | Identify trail configuration changes |
| ConfigRecorderFailures | Identify AWS Config recording problems |

Metrics may be generated through CloudWatch metric filters, service metrics, or event-driven processing, depending on the event source.

Metric names are proposed project names, not confirmation of existing AWS metrics.

---

## 6. CloudWatch Alarms

CloudWatch alarms will monitor selected security and operational metrics.

### 6.1 Planned Alarm Inventory

| Alarm | Detection objective | Severity |
|---|---|---|
| Project05-LogDeliveryFailures | Detect log delivery failures | High |
| Project05-UnauthorizedArchiveAccess | Detect unauthorized archive access | High |
| Project05-ArchiveDeletionAttempts | Detect deletion attempts | Critical |
| Project05-ObjectLockChanges | Detect changes to Object Lock configuration | Critical |
| Project05-KMSKeyChanges | Detect sensitive KMS key changes | High |
| Project05-CloudTrailChanges | Detect CloudTrail configuration changes | High |
| Project05-ConfigRecorderFailures | Detect AWS Config recorder failures | Medium |

Alarm thresholds must be selected after observing normal service behavior.

For event-based security metrics, a threshold of one occurrence may be appropriate for high-risk administrative actions.

For operational delivery metrics, thresholds should account for expected service behavior and avoid unnecessary notifications.

### 6.2 Alarm Configuration Considerations

Each alarm should define:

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

Alarm configuration must be tested using controlled events.

---

## 7. Event-Based Detection

Some security events are better detected through CloudTrail event monitoring than through periodic metric polling.

The project should consider event-driven detection for sensitive administrative operations.

### 7.1 S3 Archive Events

Monitor relevant S3 operations, including:

- DeleteObject.
- DeleteObjects.
- PutBucketPolicy.
- PutBucketEncryption.
- PutBucketVersioning.
- PutBucketObjectLockConfiguration.
- PutObjectRetention.
- PutObjectLegalHold.

These events can indicate attempts to alter archive configuration or archived evidence.

Object-level S3 data events must be enabled in CloudTrail if object-level API activity needs to be recorded.

Management event logging alone does not provide complete object-level access visibility.

### 7.2 KMS Events

Monitor security-sensitive KMS operations, including:

- DisableKey.
- ScheduleKeyDeletion.
- PutKeyPolicy.
- DisableKeyRotation.
- CreateGrant.
- RevokeGrant.

These events can affect the availability and confidentiality of archived logs.

### 7.3 IAM Events

Monitor changes involving:

- Archive deployment role.
- Archive reader role.
- Config recorder role.
- Deployment operator role.
- Role trust policies.
- Attached and inline permissions.

Unexpected permission expansion should be investigated.

---

## 8. AWS Config Monitoring

AWS Config is intended to provide configuration history and compliance visibility.

The planned recorder will monitor supported resource types in the source account.

### Monitoring Objectives

- Detect changes to relevant AWS resources.
- Maintain resource configuration history.
- Support security investigations.
- Identify configuration drift.
- Provide evidence of infrastructure changes.

The recorder and delivery channel are not deployed yet.

The project must verify recorder status and delivery health after deployment.

---

## 9. S3 Archive Monitoring

The archive bucket is a high-value security resource.

Monitoring should cover both data access and configuration changes.

### Important Events

| Event | Security significance |
|---|---|
| GetObject | Archive data access |
| PutObject | New archive data delivery |
| DeleteObject | Potential evidence deletion |
| PutBucketPolicy | Access-control modification |
| PutBucketEncryption | Encryption configuration modification |
| PutBucketVersioning | Versioning configuration modification |
| PutBucketObjectLockConfiguration | Retention configuration modification |
| PutObjectRetention | Object retention modification |

S3 object-level data events can incur additional CloudTrail charges. Enable only the required event coverage and evaluate cost before deployment.

---

## 10. Amazon SNS Notifications

Amazon SNS will provide alert delivery to the designated security operator.

### Planned Notification Flow

1. CloudWatch detects an alarm condition.
2. The alarm transitions to ALARM.
3. CloudWatch publishes a notification to an SNS topic.
4. SNS sends the notification to the subscribed endpoint.
5. The security operator reviews the event.

The SNS topic and subscription must be configured after the monitoring infrastructure is deployed.

Email subscriptions require confirmation before notifications can be delivered.

### Notification Content

Notifications should include:

- Project identifier.
- Alarm name.
- Severity.
- Affected resource.
- Detection time.
- Metric or event details.
- Recommended initial response.
- Relevant CloudWatch dashboard or log group reference.

Do not include credentials, access keys, or sensitive log contents in notification messages.

---

## 11. Operational Response

When an alarm triggers, the operator should:

1. Identify the alarm and severity.
2. Review the related CloudWatch metric.
3. Inspect the associated CloudTrail event.
4. Identify the principal and affected resource.
5. Determine whether the action was authorized.
6. Preserve relevant evidence.
7. Escalate confirmed suspicious activity.
8. Record the investigation and resolution.

For potential archive compromise, prioritize preservation of existing evidence and review of IAM and KMS changes.

Do not immediately delete or modify suspicious resources before collecting the evidence needed for investigation.

---

## 12. Monitoring Validation Plan

After deployment, perform controlled tests.

### Test 1 — Alarm State

Inspect alarm status:

```powershell
aws cloudwatch describe-alarms `
    --region ap-southeast-1
```

Expected result:

- Project 05 alarms are visible.
- Metric and threshold configurations match the design.
- Alarm actions reference the intended SNS topic.

### Test 2 — SNS Topic

List topics:

```powershell
aws sns list-topics `
    --region ap-southeast-1
```

Inspect subscriptions:

```powershell
aws sns list-subscriptions `
    --region ap-southeast-1
```

Expected result:

- The intended topic exists.
- The authorized subscription is confirmed.
- No unintended recipients are configured.

### Test 3 — Metric Filters

Inspect CloudWatch metric filters:

```powershell
aws logs describe-metric-filters `
    --region ap-southeast-1
```

Expected result:

- Required filters exist.
- Filter patterns match the intended event sources.
- Metric namespaces and names are correct.

### Test 4 — Controlled Security Event

Generate a controlled event using a dedicated test identity and disposable test resource.

Expected result:

- The event is recorded.
- The metric is generated.
- The relevant alarm transitions as expected.
- SNS delivers the notification.

Do not perform destructive testing against protected archive evidence.

### Test 5 — Delivery Health

After CloudTrail and AWS Config deployment, inspect their service status and delivery information.

Expected result:

- CloudTrail is logging.
- AWS Config recorder is recording.
- Delivery failures are investigated.
- Expected log objects appear in the archive.

---

## 13. Monitoring Security Considerations

- Restrict CloudWatch alarm modification permissions.
- Restrict SNS topic publishing and subscription management.
- Protect CloudTrail log groups and archive storage.
- Monitor changes to metric filters and alarm actions.
- Avoid exposing sensitive information in notification messages.
- Enable only necessary S3 data events to control cost.
- Keep security monitoring permissions separate from archive reader permissions.
- Review alarm thresholds to reduce false positives.
- Preserve investigation records outside the resource under investigation where practical.

---

## 14. Completion Criteria

Monitoring and alerting will be considered validated after:

- Required log sources are operational.
- CloudWatch monitoring resources are deployed.
- Security metrics are generated correctly.
- Required alarms are configured.
- SNS notification delivery is confirmed.
- Controlled test events trigger expected alarms.
- Unauthorized archive access attempts are detectable.
- Sensitive configuration changes are monitored.
- CLI evidence and screenshots are collected.