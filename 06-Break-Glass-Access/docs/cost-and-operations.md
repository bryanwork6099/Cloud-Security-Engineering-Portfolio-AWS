# Project 06 — Cost Management and Operational Procedures

## 1. Purpose

This document describes the operational procedures, cost considerations, and maintenance requirements for the AWS Break-Glass Access and Emergency Controls project.

The design provides a controlled emergency access path, centralized audit logging, security monitoring, and email alerting while keeping the emergency role separate from the normal IAM identity.

## 2. Operational Architecture

The operational workflow is:

1. An authorized administrator signs in using the designated IAM identity.
2. The administrator completes MFA authentication.
3. The administrator assumes the dedicated emergency IAM role.
4. AWS STS issues temporary role credentials.
5. Emergency actions are performed using the temporary session.
6. CloudTrail records supported management events.
7. CloudTrail delivers audit records to the dedicated S3 bucket and CloudWatch Logs.
8. CloudWatch metric filters identify selected security events.
9. CloudWatch alarms publish notifications through SNS.
10. The configured email subscriber receives the alert.

The emergency role has a maximum session duration of one hour.

## 3. Emergency Access Procedure

### 3.1 Preconditions

Before assuming the emergency role:

- Confirm that the AWS account and active identity are correct.
- Confirm that the registered MFA device is available.
- Confirm that the emergency role ARN is the intended Project 06 role.
- Confirm that emergency access is justified and authorized.
- Use an approved workstation and protected network connection.

### 3.2 Assume the Emergency Role

Use the designated IAM identity and a valid MFA code to request the emergency role session.

Example AWS CLI command:

```powershell
aws sts assume-role `
    --role-arn "arn:aws:iam::<AWS_ACCOUNT_ID>:role/Project06-BreakGlass-Emergency-Role" `
    --role-session-name "Project06BreakGlassEmergency" `
    --serial-number "arn:aws:iam::<AWS_ACCOUNT_ID>:mfa/<IAM_USER>-project06-mfa" `
    --token-code "<CURRENT_MFA_CODE>" `
    --duration-seconds 3600 `
    --region ap-southeast-1
```

The example contains placeholders. Replace them only in a protected local session.

Do not paste MFA codes, access keys, secret keys, or session tokens into documentation, source control, screenshots, or chat messages.

### 3.3 Verify the Assumed Identity

After assuming the role, verify the active identity:

```powershell
aws sts get-caller-identity
```

Confirm that the returned ARN identifies the expected assumed role:

`assumed-role/Project06-BreakGlass-Emergency-Role/`

Do not perform emergency operations until the identity has been verified.

### 3.4 Session Handling

Temporary role credentials are time-limited and expire according to the issued session duration.

When using temporary credentials through environment variables:

- Keep them within the intended PowerShell process.
- Do not save them in scripts or profile files.
- Do not print their values.
- Restore any previous environment values after the task.
- Verify the active identity before subsequent AWS operations.

Clearing local environment variables removes the credentials from that local process; it does not revoke an already issued STS session.

If immediate termination of an active session is required, use an approved AWS session-revocation procedure and evaluate the impact before changing role policies or other IAM controls.

## 4. Post-Emergency Review

After emergency access has been used:

1. Record the reason and authorization for the access.
2. Record the operator, affected resources, and actions performed.
3. Verify that the emergency session has expired or that the approved termination procedure has been completed.
4. Review relevant CloudTrail management events.
5. Inspect the CloudTrail S3 audit records and CloudWatch Logs.
6. Review related CloudWatch alarms and SNS notifications.
7. Identify unexpected configuration or permission changes.
8. Restore affected resources to their approved state.
9. Document the incident and remediation actions.
10. Confirm that normal operations can continue safely.

Emergency role usage should be reviewed independently where organizational procedures require separation of duties.

## 5. Monitoring and Alert Operations

The project uses three CloudWatch alarms.

| Alarm | Detection purpose | Notification |
|---|---|---|
| `Project06-CloudTrail-Configuration-Changes` | Selected CloudTrail configuration and logging changes | SNS email |
| `Project06-Console-Login-Failures` | Failed AWS Console login events | SNS email |
| `Project06-IAM-Policy-Changes` | Selected IAM policy-management events | SNS email |

### 5.1 Alarm Interpretation

The alarms use:

- Metric statistic: Sum
- Metric period: 300 seconds
- Evaluation periods: 1
- Datapoints to alarm: 1
- Threshold: 1
- Comparison: Greater than or equal to threshold
- Missing data: Not breaching

An alarm entering `ALARM` indicates that its configured metric met the threshold.

An alert should be investigated rather than automatically treated as proof of malicious activity.

### 5.2 Notification Response

When an email notification is received:

1. Identify the alarm name and event category.
2. Review the alarm state and metric timestamp.
3. Inspect the corresponding CloudTrail event.
4. Verify the principal and affected resource.
5. Determine whether the activity was authorized.
6. Escalate unexpected or suspicious activity through the organization's incident-response process.
7. Record the investigation outcome.

Do not rely on the email notification alone as the authoritative audit record.

## 6. Audit Log Retention and Protection

### 6.1 S3 Audit Bucket

The dedicated S3 bucket stores CloudTrail audit objects and digest files.

Configured controls include:

- S3 Block Public Access.
- Default SSE-S3 encryption.
- Bucket versioning.
- Restricted CloudTrail service-principal bucket policy.
- Source ARN and source account conditions.

The bucket is intended for audit-log storage, not general application data.

### 6.2 CloudWatch Logs

The CloudTrail log group uses a 90-day retention period.

CloudWatch Logs provides searchable event records and metric-filter integration.

The S3 bucket provides the separate audit-storage destination.

### 6.3 Log Review

Review audit records when:

- An emergency role session is used.
- A CloudTrail configuration alarm triggers.
- A console authentication failure alarm triggers.
- An IAM policy change alarm triggers.
- An unexpected permission or infrastructure change is reported.

Preserve relevant records according to the organization's incident-response and evidence-handling requirements.

## 7. Terraform Operations

The Terraform configuration is maintained under:

`06-Break-Glass-Access/terraform/`

### 7.1 Initialize

```powershell
terraform init -input=false
```

### 7.2 Validate

```powershell
terraform validate
```

### 7.3 Review Proposed Changes

```powershell
terraform plan
```

Review every proposed resource change before applying it.

Pay particular attention to:

- IAM trust policies.
- AdministratorAccess attachment.
- CloudTrail logging configuration.
- S3 bucket policy and encryption.
- CloudWatch alarm actions.
- SNS topic configuration.

### 7.4 Apply Changes

Only apply a reviewed plan after confirming the intended account, region, and change scope.

```powershell
terraform apply
```

For production-style operations, use a saved plan and apply the exact reviewed plan file.

Never apply a plan merely because Terraform generated it successfully.

### 7.5 State Protection

Terraform state may contain sensitive infrastructure information.

The following files and directories must remain excluded from source control:

- `terraform.tfstate`
- `terraform.tfstate.backup`
- `*.tfstate`
- `*.tfstate.*`
- `*.tfvars`
- `*.tfvars.json`
- `*.tfplan`
- `.terraform/`

The Terraform dependency lock file should be committed to preserve provider selection.

State files and saved plans should be stored only in an appropriately protected location.

## 8. Cost Considerations

The project uses managed AWS services with usage-based pricing.

Actual costs depend on account activity, log volume, storage consumption, retention, and regional pricing.

| Service | Cost consideration |
|---|---|
| AWS IAM | No additional charge for standard IAM role and policy management |
| AWS STS | Temporary role sessions are part of AWS identity operations |
| AWS CloudTrail | Management event pricing depends on trail and event delivery usage |
| Amazon S3 | Storage, requests, and data transfer may incur charges |
| Amazon CloudWatch Logs | Ingestion, storage, and retrieval may incur charges |
| Amazon CloudWatch alarms | Alarm pricing depends on the alarm type and region |
| Amazon SNS | Notification delivery and message volume may incur charges |
| Terraform | Open-source Terraform CLI has no AWS service usage charge |

### 8.1 Cost-Control Measures

The implementation uses the following cost-conscious choices:

- Management events only; no S3 or other data-event collection.
- A dedicated S3 audit bucket.
- SSE-S3 instead of a separately managed customer KMS key.
- A 90-day CloudWatch Logs retention period.
- Three focused metric filters and alarms.
- Email notifications rather than high-volume notification integrations.
- No continuously running compute resources.
- No automated remediation infrastructure.

### 8.2 Cost Monitoring

Review AWS billing and Cost Explorer periodically.

Pay particular attention to:

- CloudWatch Logs ingestion and storage.
- S3 audit-object growth.
- CloudTrail delivery configuration.
- CloudWatch alarm charges.
- SNS message volume.

Avoid enabling additional CloudTrail event categories or extending log retention without evaluating the associated cost and operational requirements.

## 9. Security and Maintenance Checklist

### Regular operational checks

- [ ] Verify the designated IAM user's MFA device remains available.
- [ ] Review emergency role trust policy and attached permissions.
- [ ] Confirm the emergency role session duration remains one hour.
- [ ] Confirm CloudTrail logging remains enabled.
- [ ] Check recent S3 and CloudWatch delivery status.
- [ ] Verify S3 public access block and encryption configuration.
- [ ] Review CloudWatch alarm states.
- [ ] Confirm SNS subscription remains active.
- [ ] Review unexpected authentication failures.
- [ ] Review emergency role usage.
- [ ] Check AWS billing for unexpected usage.
- [ ] Run Terraform validation and drift review after approved changes.

## 10. Operational Limitations

The project does not implement:

- Automated emergency-session revocation.
- Automated incident remediation.
- Root-account activity alarms.
- Security group change alarms.
- Complete detection of every possible IAM security change.
- CloudTrail data-event collection.
- Immutable S3 Object Lock retention.

These capabilities require additional design, testing, authorization, and cost evaluation before adoption.

## 11. Conclusion

The Project 06 operational design provides a dedicated MFA-protected emergency access role, temporary STS sessions, centralized CloudTrail auditing, focused CloudWatch detection, and SNS email notifications.

The procedures and controls establish a repeatable approach for emergency access, post-access review, audit investigation, infrastructure maintenance, and cost monitoring.