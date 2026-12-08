# Project 06 — Security Validation and Test Results

## 1. Validation Overview

This document records the security validation performed for the AWS Break-Glass Access and Emergency Controls project.

Validation covers:

- AWS identity and MFA configuration.
- Emergency IAM role trust enforcement.
- STS temporary session issuance.
- CloudTrail configuration and delivery.
- S3 audit bucket security controls.
- CloudWatch Logs integration.
- Metric filters and alarm configuration.
- SNS notification delivery.
- Terraform configuration validation and drift review.

Tests were performed using AWS CLI, Terraform, AWS Console authentication flows, and notification verification.

## 2. Test Summary

| Test area | Result | Validation method |
|---|---|---|
| AWS caller identity | PASS | AWS STS |
| MFA registration | PASS | IAM and Console authentication |
| Emergency role assumption with MFA | PASS | AWS STS |
| Emergency role assumption without MFA | PASS — denied as expected | AWS STS negative test |
| Emergency role permissions | PASS | IAM role policy inspection |
| CloudTrail multi-Region configuration | PASS | CloudTrail API |
| CloudTrail logging status | PASS | CloudTrail trail status |
| CloudTrail S3 delivery | PASS | Trail status and S3 object inspection |
| CloudTrail digest delivery | PASS | S3 object inspection |
| S3 public access block | PASS | S3 API |
| S3 encryption | PASS | S3 API |
| S3 versioning | PASS | S3 API |
| CloudWatch Logs delivery | PASS | Trail status and log inspection |
| CloudTrail configuration alarm | PASS | Actual event and SNS notification |
| Console login failure alarm | PASS | Controlled failed login and SNS notification |
| IAM policy change alarm | CONFIGURED | Alarm and metric filter inspection |
| SNS subscription | PASS | Subscription confirmation |
| SNS test notification | PASS | Email receipt |
| Terraform validation | PASS | `terraform validate` |
| Terraform drift review | PASS | `terraform plan` |

## 3. Identity and MFA Validation

### 3.1 Active AWS Identity

The AWS CLI caller identity was checked before evidence collection.

The verified identity was the authorized IAM user in the intended AWS account.

### 3.2 MFA Registration

An MFA device was successfully registered and enabled for the designated existing IAM user.

A separate AWS Console authentication session was used to verify MFA enforcement during sign-in.

An incorrect MFA code was rejected, while a valid code allowed authentication to proceed.

MFA secret material, QR codes, and one-time passwords are excluded from the evidence repository.

### 3.3 Emergency Role Trust Policy

The emergency role trust policy was inspected and validated.

The trust policy identifies the designated IAM user as the trusted principal and includes the condition:

```json
{
  "Bool": {
    "aws:MultiFactorAuthPresent": "true"
  }
}
```

IAM Access Analyzer policy validation returned no findings for the trust policy.

### 3.4 MFA-Required Role Assumption

A successful STS role-assumption test was completed using MFA.

The returned caller identity confirmed that the session used the dedicated emergency role.

A separate role-assumption request without MFA was rejected by AWS with `AccessDenied`.

**Result:** The successful and negative role-assumption tests confirmed that the emergency role trust policy enforces the MFA requirement.

## 4. CloudTrail Validation

### 4.1 Trail Configuration

The deployed trail was inspected using the CloudTrail API.

The configuration confirmed:

- Multi-Region trail enabled.
- Global service events enabled.
- Read and write management events selected.
- Log file validation enabled.
- S3 delivery configured.
- CloudWatch Logs integration configured.

Data events were not configured.

### 4.2 Logging Status

The CloudTrail trail status reported:

- Logging enabled.
- Successful recent S3 delivery.
- Successful recent CloudWatch Logs delivery.
- No reported recent S3 delivery errors.
- No reported recent CloudWatch Logs delivery errors.

### 4.3 S3 Audit Delivery

S3 object inspection confirmed that CloudTrail delivered audit log objects and digest files to the dedicated bucket.

Objects were present under the account's CloudTrail and CloudTrail-Digest prefixes.

This verified that the trail was producing audit artifacts in the configured storage destination.

### 4.4 CloudWatch Logs Delivery

CloudTrail delivery to the configured CloudWatch Logs group was verified.

The log group was also inspected to confirm the configured retention period and metric-filter definitions.

## 5. S3 Audit Bucket Security Validation

The following controls were inspected using AWS S3 APIs.

| Control | Expected configuration | Result |
|---|---|---|
| Block public ACLs | Enabled | PASS |
| Ignore public ACLs | Enabled | PASS |
| Block public bucket policies | Enabled | PASS |
| Restrict public buckets | Enabled | PASS |
| Default encryption | SSE-S3 / AES-256 | PASS |
| Versioning | Enabled | PASS |
| CloudTrail delivery policy | Restricted to designated trail | PASS |

The bucket policy restricts CloudTrail service access using the expected source trail ARN and source account conditions.

## 6. CloudWatch Monitoring Validation

### 6.1 Metric Filter Configuration

Three metric filters were inspected in the project CloudWatch Logs group.

| Metric filter | Purpose | Result |
|---|---|---|
| `Project06-IAM-Policy-Changes` | Selected IAM policy-management events | PASS — configured |
| `Project06-Console-Login-Failures` | Failed ConsoleLogin events | PASS — configured |
| `Project06-CloudTrail-Configuration-Changes` | Selected CloudTrail configuration events | PASS — configured |

Each filter publishes a metric in the `Project06/BreakGlass` namespace.

### 6.2 Alarm Configuration

Three alarms were inspected.

| Alarm | Threshold | Evaluation period | Result |
|---|---:|---:|---|
| `Project06-IAM-Policy-Changes` | 1 | 300 seconds | PASS — configured |
| `Project06-Console-Login-Failures` | 1 | 300 seconds | PASS — configured |
| `Project06-CloudTrail-Configuration-Changes` | 1 | 300 seconds | PASS — configured |

The alarms use the Sum statistic and one evaluation period. Missing data is treated as not breaching.

All three alarms were confirmed to have actions enabled and the Project 06 SNS topic configured as their notification destination.

## 7. End-to-End Alert Tests

### 7.1 CloudTrail Configuration Change Alert

A controlled CloudTrail logging operation generated a management event.

The event was delivered to CloudWatch Logs and matched the CloudTrail configuration metric filter.

The metric increased, and the corresponding CloudWatch alarm transitioned from `OK` to `ALARM`.

The configured SNS action published a notification, and the email notification was received.

The alarm subsequently returned to `OK`.

**Result: PASS — end-to-end detection and notification verified.**

### 7.2 Console Login Failure Alert

A controlled AWS Console authentication attempt used an incorrect MFA code.

AWS rejected the authentication attempt.

CloudTrail recorded the failed ConsoleLogin event. The CloudWatch metric filter matched the event, and the corresponding metric increased.

The `Project06-Console-Login-Failures` alarm transitioned from `OK` to `ALARM`.

SNS delivered the corresponding email notification.

The user subsequently authenticated using the correct MFA code.

**Result: PASS — end-to-end detection and notification verified.**

### 7.3 IAM Policy Change Alert

The IAM policy metric filter and alarm were inspected.

The filter pattern, metric namespace, threshold, evaluation settings, and SNS alarm action were verified.

A deliberate IAM policy modification was not performed solely to trigger this alarm.

**Result: PASS — configuration verified. End-to-end event triggering was not performed.**

This distinction avoids changing IAM permissions unnecessarily in the shared AWS account.

## 8. SNS Notification Validation

The SNS topic was inspected to verify its configuration.

Validation confirmed:

- The Project 06 SNS topic exists.
- One email subscription is confirmed.
- No pending subscription remains.
- The topic can publish notifications.
- A test notification was received.
- CloudWatch alarm actions reference the Project 06 topic.

Subscriber email addresses and other personal subscription details are excluded from published evidence.

## 9. Terraform Validation

### 9.1 Configuration Validation

The Terraform configuration passed:

```powershell
terraform validate
```

Result:

`Success! The configuration is valid.`

### 9.2 Resource State

Terraform state inspection confirmed 21 entries:

- 19 imported managed resources.
- 2 Terraform data sources.

### 9.3 Final Drift Review

A final Terraform plan was executed using detailed exit-code handling.

Result:

`No changes. Your infrastructure matches the configuration.`

No resource additions, modifications, or deletions were required by the final drift review.

## 10. Evidence Collection

A PowerShell evidence collector was used to retrieve the deployed configuration and validation results.

The collector captures:

- AWS caller identity metadata.
- CloudTrail configuration and status.
- CloudTrail event selectors.
- S3 public access, versioning, and encryption settings.
- CloudWatch log group and metric filters.
- CloudWatch alarm configuration.
- Emergency role and attached policies.
- CloudTrail delivery role and policies.
- SNS topic subscription counts.
- Terraform validation output.
- Terraform state resource inventory.
- Terraform final plan output.

The published evidence is sanitized to replace the AWS account ID and IAM username with placeholders.

Original unsanitized evidence is retained locally and excluded from Git source control.

Raw CloudTrail event payloads, MFA secrets, credentials, and SNS subscriber email addresses are not included in the public evidence set.

## 11. Validation Limitations

The following limitations apply to the test results:

- The IAM policy alarm was not deliberately triggered through a policy modification.
- The IAM metric filter covers only its explicitly configured event list.
- S3 data events are not enabled.
- Root-account activity alarms are not included.
- Security group change alarms are not included.
- No automated remediation workflow is implemented.
- CloudTrail delivery status reflects the most recent reported delivery information at the time of inspection.

These limitations define the tested and monitored scope of the implementation.

## 12. Conclusion

The validation confirmed that the emergency role requires MFA, that role assumption without MFA is rejected, and that successful MFA-based role assumption produces a temporary STS session.

CloudTrail audit delivery, S3 security controls, CloudWatch monitoring configuration, and SNS notifications were verified.

Two security detections—CloudTrail configuration changes and failed console authentication—were validated end to end, including email notification delivery.

Terraform validation and the final drift review confirmed that the deployed infrastructure matched the declared configuration at the time of validation.