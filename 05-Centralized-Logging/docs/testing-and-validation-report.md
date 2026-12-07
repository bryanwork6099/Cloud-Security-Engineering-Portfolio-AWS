# Project 05 — Testing and Validation Report

## 1. Purpose

This document records the testing and validation strategy for Project 05 — Secure Logging and Centralized Visibility.

The objective is to demonstrate that the architecture, security controls, cross-account access, log delivery, retention, encryption, and monitoring mechanisms operate as intended.

This report distinguishes between:

- Local configuration validation.
- AWS environment discovery.
- Infrastructure deployment validation.
- Security control testing.
- Operational and incident response testing.

**Current status:** Local Terraform and IAM template validation have been completed. Full AWS deployment and end-to-end testing remain deferred because the target archive account has not completed AWS service activation.

---

## 2. Test Environment

### 2.1 AWS Accounts

| Environment | Account ID | Purpose |
|---|---|---|
| Source / Management | `366554472163` | Logging sources and deployment operations |
| Target / Archive | `666102402326` | Centralized security log archive |

### 2.2 AWS Region

Primary deployment region:

```text
ap-southeast-1
```

### 2.3 Planned AWS Services

- AWS Organizations.
- AWS CloudTrail.
- AWS Config.
- Amazon S3.
- AWS KMS.
- Amazon VPC Flow Logs.
- Amazon CloudWatch.
- Amazon SNS.
- AWS IAM.
- Terraform.

### 2.4 Local Development Environment

| Tool | Version |
|---|---|
| AWS CLI | 2.38.1 |
| Terraform | 1.17.2 |
| Python | 3.15.2 |
| Operating system | Windows 11 |
| Shell | PowerShell |

---

## 3. Test Objectives

The validation process aims to confirm:

1. Terraform configuration is syntactically valid.
2. IAM policy templates contain valid JSON.
3. Cross-account role trust is correctly scoped.
4. The archive bucket is private.
5. S3 Versioning is enabled.
6. Object Lock retention is configured correctly.
7. KMS encryption is operational.
8. CloudTrail delivers logs successfully.
9. AWS Config records and delivers configuration history.
10. VPC Flow Logs deliver to the intended destination.
11. Monitoring alarms detect relevant events.
12. SNS notifications reach the intended recipient.
13. Unauthorized access is denied.
14. Retention protections behave as expected.
15. Investigation and recovery procedures are usable.

---

## 4. Test Execution Status

The following status labels are used:

| Status | Meaning |
|---|---|
| PASS | Test executed and expected result verified |
| FAIL | Test executed and expected result not achieved |
| PENDING | Test has not yet been executed |
| BLOCKED | Test cannot proceed because a prerequisite is unavailable |
| N/A | Test is not applicable to the current phase |

A design review or successful syntax check must not be recorded as a live AWS security test.

---

## 5. Local Terraform Validation

### 5.1 Terraform Initialization

Command executed:

```powershell
terraform init -backend=false
```

Expected result:

- Terraform initializes successfully.
- AWS provider is downloaded.
- Provider dependency lock file is created.
- No remote backend is initialized.

<badge color="success">PASS</badge> Terraform initialization completed successfully.

### 5.2 Terraform Formatting

Command executed:

```powershell
terraform fmt -check -recursive
```

Expected result:

- Terraform files follow standard formatting.
- No formatting changes are required.

<badge color="success">PASS</badge> Formatting validation completed successfully.

### 5.3 Terraform Configuration Validation

Command executed:

```powershell
terraform validate
```

Expected result:

- Terraform configuration parses successfully.
- Resource and provider references are internally consistent.
- No configuration validation errors are reported.

<badge color="success">PASS</badge> Terraform validation completed successfully.

### 5.4 Validation Limitation

These checks validate local Terraform configuration only.

They do not prove:

- AWS credentials are valid for deployment.
- The archive account is ready.
- Cross-account roles exist.
- IAM permissions are sufficient.
- Resources can be created.
- AWS service delivery works.

No Terraform plan or apply has been executed for the Project 05 archive deployment.

---

## 6. IAM Template Validation

All Project 05 IAM JSON templates were checked for valid JSON syntax.

Validation included:

- JSON parsing.
- File inventory.
- UTF-8 encoding checks.
- UTF-8 BOM checks.

Recorded result:

```text
ValidJson all True
NoUtf8Bom all True
Total JSON files: 11
```

<badge color="success">PASS</badge> All 11 IAM JSON files passed local syntax and encoding checks.

### Validation Limitation

JSON validity does not prove that:

- AWS IAM accepts every policy statement.
- Every action is supported by the target service.
- Trust relationships work.
- Service principals can deliver logs.
- Cross-account role assumptions succeed.

AWS-side IAM validation and deployment testing remain pending.

---

## 7. AWS Environment Discovery

### 7.1 Source Account Identity

The source account identity was verified.

Expected identity:

```text
arn:aws:iam::366554472163:user/inno-bryan
```

<badge color="success">PASS</badge> Source identity verification completed.

### 7.2 Organizations

The organization and member accounts were discovered.

| Item | Result |
|---|---|
| Organization ID | `o-vdb7sab3n4` |
| Management account | `366554472163` |
| Target member account | `666102402326` |
| Target account membership | ACTIVE |

<badge color="success">PASS</badge> Organization membership discovery completed.

### 7.3 CloudTrail Discovery

Initial discovery found:

- No configured CloudTrail trails.
- No CloudTrail Lake event data stores.

<badge color="success">PASS</badge> Initial CloudTrail resource discovery completed.

This is an inventory result, not a test of log delivery.

### 7.4 AWS Config Discovery

Initial discovery found:

- No configuration recorders.
- No delivery channels.
- No active recorder status.
- No configuration rules in the inspected region.

<badge color="success">PASS</badge> Initial AWS Config resource discovery completed.

### 7.5 Existing VPC Flow Logs

Two existing Flow Logs were identified for the Project 02 VPC.

| Flow Log ID | Destination | Status |
|---|---|---|
| `fl-0a3868dfdbcdc7d76` | Existing S3 bucket | ACTIVE |
| `fl-06f3bb9fcfffdda86` | Existing CloudWatch Logs group | ACTIVE |

<badge color="success">PASS</badge> Existing Flow Logs discovery completed.

Both existing destinations are to be preserved during Project 05 preparation.

---

## 8. Target Account Readiness

The target account is an Organizations member account, but its AWS service activation is incomplete.

The following service checks produced errors:

| Service | Observed result |
|---|---|
| Amazon S3 | `NotSignedUp` |
| AWS KMS | `SubscriptionRequiredException` |

The target account console also displayed a prompt to complete account setup.

<badge color="warning">BLOCKED</badge> Target account service readiness.

### Impact

The following tests cannot proceed:

- Archive bucket creation.
- Object Lock deployment.
- KMS key creation.
- Archive role creation.
- Cross-account archive deployment.
- End-to-end log delivery.
- Retention and deletion tests.
- Archive reader access validation.

Target-account activation is deliberately deferred.

No Project 05 resources should be deployed into the target account until activation is explicitly resumed.

---

## 9. Planned Infrastructure Validation

The following tests must be executed after target-account activation and infrastructure deployment.

| Test | Expected result | Status |
|---|---|---|
| Archive bucket creation | Bucket exists in target account | BLOCKED |
| S3 Public Access Block | All four settings enabled | BLOCKED |
| Bucket ownership | BucketOwnerEnforced | BLOCKED |
| Versioning | Enabled | BLOCKED |
| Object Lock | Enabled | BLOCKED |
| Default retention | 30 days GOVERNANCE | BLOCKED |
| SSE-KMS | Configured with approved key | BLOCKED |
| KMS rotation | Enabled | BLOCKED |
| Bucket policy | Delivery access restricted | BLOCKED |
| TLS-only access | Insecure transport denied | BLOCKED |

---

## 10. Planned Cross-Account IAM Validation

The cross-account design uses dedicated Project 05 roles.

Planned roles include:

- `Project05-DeploymentOperatorRole`
- `Project05-CentralizedLoggingRole`
- `Project05-LogArchiveReadRole`
- `Project05-ConfigRecorderRole`

### Validation Tests

1. Confirm the source deployment role trust policy.
2. Confirm the target deployment role trust policy.
3. Verify the unique Project 05 ExternalId.
4. Assume the source deployment role.
5. Assume the target archive deployment role.
6. Confirm the resulting account identity.
7. Verify allowed deployment operations.
8. Verify unauthorized operations are denied.
9. Confirm the archive reader cannot administer archive resources.
10. Confirm Project 01 cross-account resources remain unchanged.

Expected result:

Only authorized identities can assume the intended roles, and each role has only its required permissions.

**Status:** BLOCKED pending target-account activation and role deployment.

---

## 11. Planned Log Delivery Validation

### 11.1 CloudTrail

Expected tests:

- Trail exists.
- Organization logging configuration is correct.
- Management event coverage is enabled.
- Log file validation is enabled.
- S3 delivery succeeds.
- KMS encryption works.
- Digest files are delivered.
- `validate-logs` succeeds for a test period.

**Status:** BLOCKED.

### 11.2 AWS Config

Expected tests:

- Recorder exists.
- Recorder is recording.
- Delivery channel is configured.
- Recorder role has required permissions.
- Configuration history is delivered.
- S3 and KMS permissions work.

**Status:** BLOCKED.

### 11.3 VPC Flow Logs

Expected tests:

- Centralized destination exists.
- Delivery permissions are correct.
- Flow Log delivery is operational.
- Expected objects arrive.
- Existing destinations remain operational during migration.

**Status:** BLOCKED.

---

## 12. Planned Security Control Testing

| Test | Expected result | Status |
|---|---|---|
| Unauthorized S3 read | Access denied | BLOCKED |
| Unauthorized S3 deletion | Denied by applicable controls | BLOCKED |
| Object Lock retention verification | 30-day GOVERNANCE retention | BLOCKED |
| Unauthorized retention modification | Denied | BLOCKED |
| Unauthorized governance bypass | Denied | BLOCKED |
| Unauthorized KMS decryption | Denied | BLOCKED |
| Unauthorized key administration | Denied | BLOCKED |
| Unauthorized role assumption | Denied | BLOCKED |
| Public archive access | Not permitted | BLOCKED |
| Non-TLS archive access | Denied | BLOCKED |

Use disposable test objects and dedicated test identities.

Do not conduct destructive testing against actual security evidence.

---

## 13. Planned Monitoring Validation

| Test | Expected result | Status |
|---|---|---|
| CloudTrail security event detection | Event recorded | BLOCKED |
| S3 archive event detection | Relevant activity detected | BLOCKED |
| KMS administration detection | Sensitive operation detected | BLOCKED |
| CloudWatch metric generation | Expected metric published | BLOCKED |
| CloudWatch alarm | Expected state transition | BLOCKED |
| SNS delivery | Notification received | BLOCKED |
| AWS Config recorder monitoring | Recorder status visible | BLOCKED |
| Log delivery failure detection | Failure is detectable | BLOCKED |

---

## 14. Planned Incident Response Validation

The following simulations should be performed after deployment:

1. Generate an unauthorized archive access attempt.
2. Generate a controlled Object Lock-protected deletion attempt.
3. Generate a controlled KMS permission failure.
4. Simulate a log delivery configuration error in a test environment.
5. Confirm CloudTrail records the relevant administrative events.
6. Confirm monitoring detects the selected events.
7. Execute the incident investigation procedure.
8. Preserve evidence and document findings.
9. Restore the test environment to its approved configuration.

Expected result:

The security operator can identify the event, determine the affected identity and resource, preserve evidence, and follow the documented response procedure.

**Status:** BLOCKED pending deployment.

---

## 15. Test Evidence Requirements

Evidence must be collected for each completed validation activity.

Recommended evidence structure:

```text
evidence/
├── cli/
│   ├── README.md
│   ├── terraform-validation.txt
│   ├── iam-json-validation.txt
│   ├── aws-environment-discovery.txt
│   ├── archive-validation.txt
│   ├── iam-validation.txt
│   ├── log-delivery-validation.txt
│   ├── retention-validation.txt
│   └── monitoring-validation.txt
└── screenshots/
    └── README.md
```

Only create evidence files for commands and tests that have actually been executed.

For blocked tests, record the reason rather than fabricating successful output.

### Sensitive Information

Before publishing evidence:

- Remove access keys and secret keys.
- Remove session tokens.
- Remove ExternalId values.
- Remove private credentials.
- Avoid publishing sensitive log contents.
- Review account-specific information.
- Never publish private keys or certificates.

---

## 16. Current Test Summary

| Test category | Result |
|---|---|
| Terraform initialization | PASS |
| Terraform formatting | PASS |
| Terraform validation | PASS |
| IAM JSON syntax validation | PASS |
| Source account identity discovery | PASS |
| Organizations discovery | PASS |
| CloudTrail resource discovery | PASS |
| AWS Config resource discovery | PASS |
| Existing Flow Logs discovery | PASS |
| Target account service readiness | BLOCKED |
| Archive infrastructure deployment | BLOCKED |
| Cross-account IAM deployment | BLOCKED |
| CloudTrail delivery testing | BLOCKED |
| AWS Config delivery testing | BLOCKED |
| Centralized Flow Logs testing | BLOCKED |
| Object Lock testing | BLOCKED |
| KMS testing | BLOCKED |
| Monitoring testing | BLOCKED |
| Incident simulation | BLOCKED |

---

## 17. Overall Assessment

Project 05 has completed its initial architecture, local Terraform preparation, IAM template syntax validation, and source-account environment discovery.

The prepared Terraform configuration passed local formatting and validation checks.

The IAM JSON templates passed local parsing and encoding checks.

The source account's existing logging resources were inventoried to prevent accidental duplication or modification.

However, the archive account has not completed AWS service activation. Consequently, the archive infrastructure, cross-account deployment, centralized delivery, retention controls, and monitoring have not been deployed or tested.

The project must not be described as fully deployed or production-ready.

---

## 18. Final Completion Criteria

Project 05 can be considered complete only after:

- Target account service activation is complete.
- Cross-account IAM roles are deployed and validated.
- Archive S3 bucket is deployed.
- Object Lock and Versioning are verified.
- KMS encryption is verified.
- CloudTrail organization logging is operational.
- AWS Config recording and delivery are operational.
- VPC Flow Logs centralized delivery is validated.
- CloudWatch monitoring and SNS notifications are operational.
- Unauthorized access tests pass.
- Retention and integrity tests pass.
- Incident response tests are completed.
- CLI evidence is collected.
- Screenshots are collected.
- Documentation is reviewed for accuracy.
- Project files and evidence are committed and pushed to the central GitHub repository.

**Final status:** Architecture and local preparation completed. AWS deployment and end-to-end validation remain deferred pending target-account activation.