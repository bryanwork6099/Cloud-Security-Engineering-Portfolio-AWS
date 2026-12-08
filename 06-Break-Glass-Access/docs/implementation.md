# Project 06 — Implementation Guide

## 1. Overview

This document describes the implementation of the AWS Break-Glass Access and Emergency Controls solution.

The implementation establishes:

- MFA-protected emergency role assumption.
- A dedicated IAM emergency role with temporary administrative access.
- Multi-Region AWS CloudTrail management-event auditing.
- Protected S3 audit-log storage.
- CloudWatch Logs integration and metric filters.
- CloudWatch alarms for selected security events.
- SNS email notifications.
- Terraform-based infrastructure management and drift validation.

The implementation uses an existing authorized IAM user and does not create additional IAM users.

## 2. AWS Environment

| Setting | Configuration |
|---|---|
| AWS account | `<AWS_ACCOUNT_ID>` |
| Primary deployment Region | `ap-southeast-1` |
| CloudTrail coverage | Multi-Region |
| Infrastructure as Code | Terraform |
| AWS provider | HashiCorp AWS provider |
| Audit storage | Amazon S3 |
| Monitoring | Amazon CloudWatch |
| Notifications | Amazon SNS |

CloudTrail is configured for multi-Region management-event collection. The primary infrastructure resources are deployed in `ap-southeast-1`.

## 3. IAM Emergency Access Implementation

### 3.1 MFA Configuration

A registered MFA device is enabled for the designated existing IAM user.

MFA is required before the user can assume the emergency role.

The MFA device is registered through AWS IAM security credentials and verified through a successful AWS Console authentication flow.

MFA secret material, QR codes, and one-time passwords are not stored in the project repository.

### 3.2 Emergency Role

The dedicated role is:

`Project06-BreakGlass-Emergency-Role`

Its trust policy identifies the designated IAM user as the trusted principal and requires the condition:

```json
{
  "Bool": {
    "aws:MultiFactorAuthPresent": "true"
  }
}
```

The role has a maximum session duration of 3,600 seconds.

The AWS managed policy `AdministratorAccess` is attached to the role to provide emergency administrative permissions.

This is a deliberately privileged role. Its trust policy, MFA requirement, short session duration, and CloudTrail audit coverage are essential security controls.

### 3.3 Role Assumption

The emergency role is assumed through AWS STS using MFA authentication.

The successful validation confirmed that the resulting caller identity used the assumed-role session ARN.

A separate negative test attempted role assumption without MFA. AWS rejected the request with `AccessDenied`.

The role assumption test therefore verified both the successful MFA path and the rejection of a request without MFA.

## 4. CloudTrail Implementation

### 4.1 Trail Configuration

Trail name:

`project06-breakglass-trail`

Configuration:

| Setting | Value |
|---|---|
| Multi-Region trail | Enabled |
| Global service events | Enabled |
| Management events | Read and write |
| Data events | Not configured |
| Log file validation | Enabled |
| S3 delivery | Enabled |
| CloudWatch Logs integration | Enabled |
| Logging status | Enabled |

The trail records management events across AWS Regions and supports centralized auditing of account-level administrative activity.

### 4.2 S3 Audit Bucket

Bucket:

`project06-breakglass-audit-<AWS_ACCOUNT_ID>`

Security configuration:

- Block Public Access enabled.
- Default server-side encryption using SSE-S3.
- Versioning enabled.
- CloudTrail-only bucket access policy.
- Source ARN and source account restrictions on CloudTrail delivery permissions.

The bucket policy allows the CloudTrail service principal to perform the required bucket ACL check and log-object delivery operations.

The policy restricts delivery to the designated trail and account.

### 4.3 CloudTrail Delivery to CloudWatch Logs

Log group:

`/aws/cloudtrail/project06-breakglass`

Retention:

`90 days`

A dedicated IAM delivery role is configured for CloudTrail.

Role:

`Project06-CloudTrail-CloudWatchLogs-Role`

The associated IAM policy grants the CloudTrail service the permissions required to create log streams and publish log events to the project log group.

The role trust policy restricts service assumption using the designated CloudTrail trail ARN and AWS account condition.

## 5. CloudWatch Metric Filter Implementation

The CloudWatch log group contains three metric filters.

Namespace:

`Project06/BreakGlass`

### 5.1 IAM Policy Change Filter

Filter:

`Project06-IAM-Policy-Changes`

Metric:

`IAMPolicyChanges`

The filter identifies selected IAM policy-management events, including:

- `AttachUserPolicy`
- `AttachRolePolicy`
- `PutUserPolicy`
- `PutRolePolicy`
- `DetachUserPolicy`
- `DetachRolePolicy`
- `DeleteUserPolicy`
- `DeleteRolePolicy`
- `CreatePolicy`
- `DeletePolicy`
- `CreatePolicyVersion`
- `SetDefaultPolicyVersion`

This is a defined event list, not comprehensive coverage of every IAM security configuration change.

### 5.2 Console Login Failure Filter

Filter:

`Project06-Console-Login-Failures`

Metric:

`ConsoleLoginFailures`

The filter identifies failed AWS Console `ConsoleLogin` events recorded by CloudTrail.

### 5.3 CloudTrail Configuration Change Filter

Filter:

`Project06-CloudTrail-Configuration-Changes`

Metric:

`CloudTrailConfigurationChanges`

The filter identifies selected CloudTrail management events:

- `CreateTrail`
- `UpdateTrail`
- `DeleteTrail`
- `StartLogging`
- `StopLogging`
- `PutEventSelectors`

This supports monitoring of changes to the audit trail and its logging configuration.

## 6. CloudWatch Alarm Configuration

Three CloudWatch alarms evaluate the metrics produced by the filters.

| Alarm | Metric |
|---|---|
| `Project06-IAM-Policy-Changes` | `IAMPolicyChanges` |
| `Project06-Console-Login-Failures` | `ConsoleLoginFailures` |
| `Project06-CloudTrail-Configuration-Changes` | `CloudTrailConfigurationChanges` |

Alarm evaluation settings:

| Parameter | Value |
|---|---|
| Statistic | Sum |
| Period | 300 seconds |
| Evaluation periods | 1 |
| Datapoints to alarm | 1 |
| Threshold | 1 |
| Comparison | Greater than or equal to threshold |
| Missing data | Not breaching |
| Alarm actions | Project 06 SNS topic |

Each alarm is configured to publish notifications to:

`Project06-BreakGlass-Alerts`

## 7. SNS Notification Implementation

SNS topic:

`Project06-BreakGlass-Alerts`

The topic has a confirmed email subscription.

CloudWatch alarm actions publish notifications to the topic when an alarm enters the ALARM state.

The subscription confirmation process was completed, and a test notification was successfully delivered.

The SNS email subscription is maintained separately from the Terraform-managed topic configuration.

## 8. Terraform Implementation

Terraform configuration is maintained in:

`06-Break-Glass-Access/terraform/`

The configuration is organized by infrastructure responsibility.

| File | Purpose |
|---|---|
| `versions.tf` | Terraform and provider version requirements |
| `providers.tf` | AWS provider and account validation |
| `variables.tf` | Deployment variables |
| `terraform.tfvars.example` | Example variable values |
| `s3.tf` | Audit bucket, encryption, versioning, and bucket policy |
| `cloudtrail.tf` | CloudTrail trail and event selectors |
| `cloudwatch.tf` | CloudWatch log group and retention |
| `iam.tf` | Emergency role and CloudTrail delivery permissions |
| `monitoring.tf` | SNS topic, metric filters, and alarms |
| `imports.tf` | Existing resource import declarations |
| `.terraform.lock.hcl` | Provider dependency lock file |

### 8.1 Existing Resource Import

The deployed infrastructure was imported into Terraform state rather than recreated.

The import operation completed with:

- 19 resources imported.
- 0 resources added.
- 4 resources changed.
- 0 resources destroyed.

The changes reasserted the configured CloudTrail event selector and metric-filter settings.

### 8.2 Validation and Drift Review

Terraform validation completed successfully.

A subsequent Terraform plan reported no changes, confirming that the managed infrastructure matched the declared configuration at the time of the final review.

The Terraform state file, saved plan files, and provider working directory are excluded from source control.

## 9. Operational Workflow

### Emergency access

1. Authenticate using the designated IAM user.
2. Complete MFA verification.
3. Request the emergency role through AWS STS.
4. Verify the assumed-role identity.
5. Perform only the required emergency administrative work.
6. Allow the temporary session to expire or stop using it after the operation.

### Audit and monitoring

1. CloudTrail records management activity.
2. CloudTrail delivers audit files to S3.
3. CloudTrail publishes management events to CloudWatch Logs.
4. Metric filters evaluate selected event patterns.
5. CloudWatch alarms evaluate the resulting metrics.
6. SNS sends notifications when configured alarm conditions are met.

### Terraform maintenance

1. Review the active AWS identity and account.
2. Review Terraform configuration and variables.
3. Run `terraform validate`.
4. Run `terraform plan`.
5. Review all proposed changes before applying.
6. Apply only changes that have been explicitly reviewed and authorized.

## 10. Security and Cost Considerations

### Security

- Protect MFA registration material and temporary credentials.
- Keep the emergency role trust policy restricted to the designated principal.
- Avoid routine use of the emergency role.
- Review role permissions periodically.
- Preserve CloudTrail log file validation.
- Keep the S3 audit bucket private.
- Review CloudWatch alarm notifications and audit records.
- Never commit Terraform state, saved plans, credentials, or secret material.

### Cost

Potential AWS charges include:

- S3 storage and request charges for CloudTrail log and digest files.
- CloudWatch Logs ingestion and storage.
- CloudWatch alarms and metric usage.
- SNS notification delivery where applicable.

CloudTrail management-event pricing depends on the account's existing trail configuration and applicable free-tier allowances. Additional trails and copies of management events can incur charges.

S3 data events are not enabled, avoiding their additional event-logging charges.

The 90-day CloudWatch Logs retention setting limits the retention period for the integrated log group.

## 11. Conclusion

The implementation provides a controlled emergency-access mechanism with MFA enforcement, temporary administrative sessions, multi-Region management-event auditing, protected S3 log storage, CloudWatch security monitoring, and SNS notifications.

Terraform provides a repeatable infrastructure definition and a mechanism for reviewing configuration drift.