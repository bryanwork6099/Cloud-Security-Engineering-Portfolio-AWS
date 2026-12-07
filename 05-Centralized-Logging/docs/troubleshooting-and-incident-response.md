# Project 05 — Troubleshooting and Incident Response

## 1. Purpose

This document defines troubleshooting procedures and incident response guidance for Project 05 — Secure Logging and Centralized Visibility.

The objective is to help security operators identify, investigate, and respond to failures or suspicious activity affecting centralized security logging.

The procedures cover:

- CloudTrail delivery failures.
- AWS Config recording and delivery failures.
- VPC Flow Logs delivery failures.
- S3 archive access problems.
- KMS encryption and decryption errors.
- Object Lock retention issues.
- IAM permission problems.
- Suspicious archive administration.
- Monitoring and alert delivery failures.

The runbook supports operational troubleshooting, evidence preservation, security investigation, containment, and recovery.

## 2. Incident Response Principles

The following principles apply to all Project 05 incidents:

1. Preserve existing evidence.
2. Avoid unnecessary modifications to affected resources.
3. Identify the principal responsible for the activity.
4. Establish the affected resource and time period.
5. Review CloudTrail events and relevant service logs.
6. Confirm whether the activity was authorized.
7. Contain confirmed unauthorized access.
8. Restore service using approved procedures.
9. Document the investigation and resolution.

Do not delete suspicious logs or modify protected evidence as an initial response.

## 3. Incident Severity

| Severity | Description | Example |
|---|---|---|
| Critical | Potential compromise or loss of archived evidence | Unauthorized archive deletion or KMS key deletion scheduling |
| High | Significant security control or logging failure | Unauthorized bucket policy change |
| Medium | Operational issue affecting visibility | AWS Config delivery failure |
| Low | Limited issue with no immediate security impact | Noncritical monitoring configuration warning |

Severity should be adjusted based on the actual business and security impact.

## 4. Initial Incident Investigation

When a security alarm or operational failure occurs, begin with the following checks.

### 4.1 Verify AWS Identity

```powershell
aws sts get-caller-identity
```

Confirm:

- Expected AWS account.
- Expected IAM user or assumed role.
- Correct credential context.

Do not continue administrative operations if the identity is unexpected.

### 4.2 Verify Region

```powershell
aws configure get region
```

The primary application region is:

```text
ap-southeast-1
```

CloudFront-scoped AWS WAF resources and some global service operations may require a different control-plane region. Verify the relevant service requirements before running commands.

### 4.3 Identify the Affected Resource

Record:

- Resource name and ARN.
- AWS account.
- Region.
- Detection time.
- Alarm name or error message.
- Suspected principal.
- Relevant request ID, if available.

### 4.4 Preserve Evidence

Collect relevant CloudTrail events, CloudWatch logs, service status, and configuration details.

Store investigation evidence in an approved location with restricted access.

## 5. CloudTrail Troubleshooting

### 5.1 Trail Not Found

Check configured trails:

```powershell
aws cloudtrail describe-trails `
    --include-shadow-trails `
    --region ap-southeast-1
```

Possible causes:

- Trail has not been created.
- Trail exists in a different region.
- Incorrect account or credentials.
- Trail was deleted.
- The command is using the wrong AWS profile or assumed role.

### 5.2 Trail Not Logging

Inspect trail status:

```powershell
aws cloudtrail get-trail-status `
    --name "<TRAIL-NAME-OR-ARN>" `
    --region ap-southeast-1
```

Review:

- `IsLogging`.
- `LatestDeliveryError`.
- `LatestNotificationError`.
- `LatestDeliveryTime`.
- `LatestDigestDeliveryTime`.

Possible causes include:

- S3 bucket policy errors.
- Incorrect trail configuration.
- KMS key permission problems.
- Delivery service errors.
- Incorrect trail or account configuration.

### 5.3 CloudTrail S3 Delivery Failure

Verify:

- The archive bucket exists in the expected account.
- CloudTrail has the required bucket permissions.
- The expected object prefix is allowed.
- The KMS key policy permits the required CloudTrail operations.
- The configured region and trail ARN are correct.
- The trail is configured to deliver to the intended archive destination.

Do not broaden the bucket policy to `Principal: "*"` as a troubleshooting shortcut.

### 5.4 CloudTrail Integrity Validation

Validate the relevant log period:

```powershell
aws cloudtrail validate-logs `
    --trail-arn "<CLOUDTRAIL-TRAIL-ARN>" `
    --start-time "<START-TIME>" `
    --end-time "<END-TIME>" `
    --region ap-southeast-1
```

Review the results for missing log files, modified log files, and invalid digest signatures.

Preserve the validation output as part of the investigation record.

## 6. AWS Config Troubleshooting

### 6.1 Recorder Not Found

```powershell
aws configservice describe-configuration-recorders `
    --region ap-southeast-1
```

### 6.2 Recorder Status

```powershell
aws configservice describe-configuration-recorder-status `
    --region ap-southeast-1
```

Review whether the recorder is recording and whether delivery errors are reported.

### 6.3 Delivery Channel

```powershell
aws configservice describe-delivery-channels `
    --region ap-southeast-1
```

Possible causes of delivery failures:

- Invalid S3 bucket policy.
- Incorrect recorder role.
- Missing IAM permissions.
- KMS key policy restrictions.
- Incorrect delivery channel configuration.

### 6.4 Config Staging and Replication

Project 05 uses a source-account Config staging bucket followed by same-region cross-account S3 replication to the archive bucket.

When Config objects are missing from the archive, investigate both delivery stages.

**Source staging checks:**

1. Confirm the AWS Config recorder is recording.
2. Inspect the delivery channel.
3. Review the Config recorder role permissions.
4. Verify the staging bucket policy.
5. Verify the staging KMS key permissions.
6. Confirm that expected Config objects arrive in the staging bucket.

**Replication checks:**

1. Inspect the source bucket replication configuration.
2. Verify the replication role trust policy.
3. Review source object and source KMS permissions.
4. Review destination bucket and destination KMS permissions.
5. Inspect replication status for affected object versions.
6. Confirm that the replication rule covers the Config prefix.

Inspect the replication configuration:

```powershell
aws s3api get-bucket-replication `
    --bucket "<CONFIG-STAGING-BUCKET>" `
    --region ap-southeast-1
```

Inspect an affected object version:

```powershell
aws s3api head-object `
    --bucket "<CONFIG-STAGING-BUCKET>" `
    --key "<OBJECT-KEY>" `
    --version-id "<VERSION-ID>" `
    --region ap-southeast-1
```

Review the returned replication status where available.

### 6.5 Recovery

1. Identify the failing component.
2. Review the relevant IAM role and trust policy.
3. Verify S3 bucket policy permissions.
4. Verify source and destination KMS permissions.
5. Inspect the replication rule and object prefix.
6. Correct only the identified configuration issue.
7. Confirm recorder and delivery status.
8. Verify that subsequent objects reach the archive.

Avoid replacing the recorder role, replication role, or bucket policy without identifying the root cause.

## 7. VPC Flow Logs Troubleshooting

Project 05 preserves the existing Flow Logs destinations and configurations.

Existing source-account Flow Logs:

| Flow Log | Destination | Status at discovery |
|---|---|---|
| `<EXISTING_FLOW_LOG_S3>` | Existing S3 bucket | ACTIVE |
| `<EXISTING_FLOW_LOG_CLOUDWATCH>` | CloudWatch Logs | ACTIVE |

These existing resources must not be removed or modified as an initial troubleshooting step.

### 7.1 Inspect Flow Logs

```powershell
aws ec2 describe-flow-logs `
    --region ap-southeast-1
```

Review:

- `FlowLogId`.
- `FlowLogStatus`.
- `DeliverLogsStatus`.
- `DeliverLogsErrorMessage`.
- `LogDestination`.
- `TrafficType`.

### 7.2 Common Causes

- Invalid destination ARN.
- Missing S3 bucket delivery permissions.
- Missing CloudWatch Logs permissions.
- Incorrect IAM role.
- KMS key permission problems.
- Destination resource unavailable.
- Incorrect VPC or traffic-type configuration.

### 7.3 Recovery

1. Confirm the Flow Log is associated with the expected VPC.
2. Verify destination resource availability.
3. Review delivery permissions.
4. Check delivery status and error messages.
5. Validate newly delivered log records.
6. Preserve the existing working destinations.
7. Confirm that troubleshooting has not disrupted other logging resources.

Do not create duplicate Flow Logs as an initial troubleshooting step.

## 8. S3 Archive Troubleshooting

### 8.1 Access Denied

Inspect the following:

- IAM identity policy.
- Bucket policy.
- S3 Block Public Access.
- Object ownership configuration.
- Object Lock retention.
- KMS key policy.
- Explicit deny statements.
- Requested object prefix.
- Cross-account role trust and permissions.

Inspect the bucket policy:

```powershell
aws s3api get-bucket-policy `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

### 8.2 Versioning Status

```powershell
aws s3api get-bucket-versioning `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

### 8.3 Object Lock Configuration

```powershell
aws s3api get-object-lock-configuration `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

### 8.4 Object Retention

```powershell
aws s3api get-object-retention `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --key "<OBJECT-KEY>" `
    --region ap-southeast-1
```

### 8.5 Deletion Denied

A deletion failure may be expected when an object version is protected by Object Lock.

Check:

- Retention mode.
- Retain-until date.
- Governance bypass permissions.
- Whether the request targets an object version.
- Applicable IAM and bucket policies.

Do not attempt to bypass retention on actual security evidence.

## 9. KMS Troubleshooting

### 9.1 Access Denied

Potential causes:

- Missing IAM permission.
- Key policy does not authorize the principal.
- Incorrect encryption context.
- Incorrect `kms:ViaService` condition.
- Wrong key ARN or region.
- Key disabled or pending deletion.
- Source or destination key permissions missing during replication.

### 9.2 Inspect Key

```powershell
aws kms describe-key `
    --key-id "<KMS-KEY-ID>" `
    --region ap-southeast-1
```

### 9.3 Inspect Key Policy

```powershell
aws kms get-key-policy `
    --key-id "<KMS-KEY-ID>" `
    --policy-name default `
    --region ap-southeast-1
```

### 9.4 Inspect Rotation Status

```powershell
aws kms get-key-rotation-status `
    --key-id "<KMS-KEY-ID>" `
    --region ap-southeast-1
```

### 9.5 Recovery

1. Verify the caller identity.
2. Confirm the key is enabled.
3. Inspect the key policy.
4. Verify encryption context requirements.
5. Verify the relevant service principal permissions.
6. Check whether the operation requires the staging key or archive key.
7. Correct the minimum required permission.
8. Perform a controlled encryption or decryption test.

Do not disable encryption or replace the KMS key as a shortcut.

## 10. IAM and Cross-Account Troubleshooting

Project 05 uses separate roles for deployment, archive administration, archive reading, Config recording, and S3 replication.

### 10.1 Deployment Role Chain

The expected deployment chain is:

1. Authorized source identity assumes `Project05-DeploymentOperatorRole`.
2. Terraform uses the source deployment role credentials.
3. The archive provider assumes `Project05-CentralizedLoggingRole` using its dedicated ExternalId.
4. Archive operations are performed within the target account permissions.

The archive reader role is assumed separately through the source security reader role.

### 10.2 Common Problems

| Problem | Possible cause |
|---|---|
| AccessDenied on AssumeRole | Trust policy or source permission issue |
| ExternalId mismatch | Incorrect Project 05 ExternalId |
| Invalid principal | Role ARN or account mismatch |
| AccessDenied on S3 | Missing IAM or bucket policy permission |
| KMS AccessDenied | Key policy or encryption context restriction |
| Replication AccessDenied | Missing source or destination replication permissions |
| Config delivery failure | Recorder role or staging bucket permission issue |

### 10.3 Investigation

Verify the current identity:

```powershell
aws sts get-caller-identity
```

Inspect the target role trust policy:

```powershell
aws iam get-role `
    --role-name "Project05-CentralizedLoggingRole"
```

Inspect the source deployment role:

```powershell
aws iam get-role `
    --role-name "Project05-DeploymentOperatorRole"
```

Never reuse the Project 01 ExternalId for Project 05.

Do not modify the existing Project 01 cross-account audit role as a troubleshooting measure.

## 11. Suspicious Archive Activity

Treat the following activity as potentially suspicious until verified:

- Unexpected `DeleteObject` or `DeleteObjects` requests.
- Unauthorized bucket policy changes.
- Unexpected Object Lock configuration changes.
- KMS key disablement.
- KMS key deletion scheduling.
- Unexpected IAM policy changes.
- Unexpected role trust policy changes.
- Unrecognized archive access.
- Unexpected changes to CloudTrail configuration.
- Unexpected modifications to S3 replication configuration.

### 11.1 Response Procedure

1. Identify the CloudTrail event.
2. Record the event time and AWS account.
3. Identify the principal and source IP address when available.
4. Identify the affected resource.
5. Determine whether the action was authorized.
6. Preserve related logs and evidence.
7. Contain unauthorized credentials or permissions through approved procedures.
8. Review other affected resources.
9. Verify logging and encryption controls remain operational.
10. Document findings and recovery actions.

Do not assume that an access-denied event means evidence was modified. Confirm the actual API result and associated resource state.

## 12. Potential Archive Compromise

If unauthorized archive administration is suspected, use the following response process.

### 12.1 Immediate Actions

- Preserve available CloudTrail and CloudWatch evidence.
- Verify the current AWS identity.
- Identify affected roles and credentials.
- Review recent IAM and KMS policy changes.
- Review S3 bucket policy changes.
- Review Object Lock configuration.
- Determine whether archived object versions remain protected.
- Escalate to the authorized account administrator.

### 12.2 Containment

Containment actions may include:

- Revoking unauthorized sessions or permissions.
- Restricting compromised principals.
- Disabling compromised credentials where appropriate.
- Restoring approved IAM and bucket policies.
- Restricting administrative access to the archive.

Containment must be coordinated carefully to avoid disrupting legitimate log delivery or destroying investigation evidence.

Preserve the permissions required for CloudTrail, AWS Config replication, and other approved delivery services.

### 12.3 Recovery

After containment:

1. Confirm CloudTrail logging is operational.
2. Confirm S3 delivery is operational.
3. Confirm AWS Config recording and replication are operational.
4. Confirm KMS key availability.
5. Confirm Object Lock settings.
6. Validate the integrity of available CloudTrail logs.
7. Review the scope and duration of any logging gap.
8. Record the incident and corrective actions.

## 13. Monitoring and Alert Delivery Troubleshooting

### 13.1 Alarm Not Triggering

Inspect alarms:

```powershell
aws cloudwatch describe-alarms `
    --region ap-southeast-1
```

Check:

- Metric namespace.
- Metric name.
- Dimensions.
- Metric filter pattern.
- Threshold.
- Evaluation period.
- Missing-data treatment.
- Alarm actions.

### 13.2 SNS Notification Not Received

Inspect topics:

```powershell
aws sns list-topics `
    --region ap-southeast-1
```

Inspect subscriptions:

```powershell
aws sns list-subscriptions `
    --region ap-southeast-1
```

Check whether:

- The subscription is confirmed.
- The correct topic is configured in the alarm.
- The alarm action is enabled.
- The notification endpoint is correct.
- The recipient's email system has filtered the message.

Do not place sensitive credentials or full security log contents in alert messages.

### 13.3 Missing S3 Object-Level Events

S3 object-level activity requires appropriate CloudTrail data event configuration.

Management events alone do not provide complete object-level access visibility.

Review the trail event selectors and confirm that the intended archive resources are included.

## 14. Evidence Collection

For each incident, preserve:

- Incident identifier.
- Detection time.
- AWS account and region.
- Affected resource ARN.
- CloudTrail event details.
- CloudWatch alarm details.
- Relevant service status.
- IAM identity and role information.
- S3 and KMS configuration evidence.
- CLI command output.
- Screenshots where appropriate.
- Investigation timeline.
- Containment actions.
- Recovery actions.
- Final outcome.

Store evidence in an approved restricted location.

Do not commit credentials, session tokens, private keys, sensitive log contents, or account secrets to the public GitHub repository.

## 15. Post-Incident Review

After resolving an incident:

1. Identify the root cause.
2. Determine the impact and exposure period.
3. Identify any missing or delayed logs.
4. Review whether monitoring detected the event.
5. Identify gaps in IAM, S3, KMS, or CloudWatch controls.
6. Document corrective actions.
7. Update this runbook when necessary.
8. Retest affected security controls.

The review should distinguish between confirmed facts, suspected causes, and unresolved questions.

## 16. Operational Security Considerations

The following practices apply throughout troubleshooting and incident response:

- Use the authorized IAM identity and dedicated Project 05 roles.
- Prefer temporary credentials over long-term access keys.
- Preserve existing Flow Logs destinations.
- Avoid broadening S3 bucket policies to resolve access problems.
- Do not bypass Object Lock retention on actual evidence.
- Do not disable or delete KMS keys as a troubleshooting shortcut.
- Keep source staging and archive KMS permissions separate.
- Preserve CloudTrail and AWS Config delivery permissions during containment.
- Record all sensitive administrative changes.
- Sanitize evidence before sharing or publishing it.

## 17. Conclusion

Project 05 uses a structured troubleshooting and incident response approach to support centralized security logging and evidence preservation.

The runbook provides procedures for diagnosing CloudTrail, AWS Config, VPC Flow Logs, S3, KMS, IAM, and monitoring issues. It also establishes response guidance for suspicious archive activity and potential compromise.

The architecture's separation of CloudTrail direct archive delivery, AWS Config staging and replication, dedicated IAM roles, encrypted storage, and Object Lock retention provides clear investigation boundaries.

Following these procedures helps security operators preserve evidence, identify the source of failures, contain unauthorized activity, and restore logging services without weakening the archive's security controls.