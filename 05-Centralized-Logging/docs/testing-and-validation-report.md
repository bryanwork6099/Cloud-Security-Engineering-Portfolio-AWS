# Project 05 — Testing and Validation Report

## 1. Purpose

This document describes the testing and validation approach for Project 05 — Secure Logging and Centralized Visibility.

The objective is to establish validation procedures for the architecture, security controls, cross-account access, log delivery, retention, encryption, and monitoring mechanisms.

The report covers five validation areas:

- Local configuration validation.
- AWS environment discovery.
- Infrastructure configuration validation.
- Security control testing.
- Operational and incident response testing.

Testing distinguishes between configuration correctness, AWS resource configuration, and actual runtime behavior. A successful syntax check or design review is not treated as proof of successful AWS service operation.

## 2. Test Environment

### 2.1 AWS Accounts

| Environment | Account ID | Purpose |
|---|---|---|
| Source / Management | `<SOURCE_ACCOUNT_ID>` | Logging sources and deployment operations |
| Target / Archive | `<ARCHIVE_ACCOUNT_ID>` | Centralized security log archive |

### 2.2 AWS Region

Primary deployment region:

```text
ap-southeast-1
```

### 2.3 AWS Services

The architecture uses:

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

## 3. Test Objectives

The validation strategy covers the following security and operational requirements:

1. Terraform configuration is syntactically valid.
2. IAM policy templates contain valid JSON.
3. Cross-account role trust is appropriately scoped.
4. The archive bucket is private.
5. S3 Versioning is enabled.
6. Object Lock retention is configured correctly.
7. KMS encryption is configured and operational.
8. CloudTrail delivers logs successfully.
9. AWS Config records and delivers configuration history.
10. VPC Flow Logs deliver to the intended destinations.
11. Monitoring detects relevant security events.
12. SNS notifications reach the intended recipients.
13. Unauthorized access is denied.
14. Retention protections behave as expected.
15. Investigation and recovery procedures support evidence preservation.

## 4. Validation Methodology

Validation is organized into the following categories.

| Category | Validation approach |
|---|---|
| Terraform configuration | Initialization, formatting, and configuration validation |
| IAM templates | JSON parsing, encoding, and policy review |
| AWS environment | Account identity, Organizations, and service inventory |
| Infrastructure | AWS CLI inspection of deployed resource configurations |
| Security controls | Controlled authorization, retention, encryption, and access tests |
| Log delivery | Inspection of delivered objects and service delivery configuration |
| Monitoring | Metric, alarm, and notification testing |
| Incident response | Controlled simulations and evidence preservation |

Each test should have a recorded command or procedure, expected result, actual output, and supporting evidence.

## 5. Local Terraform Validation

### 5.1 Terraform Initialization

Command:

```powershell
terraform init -backend=false
```

Validation objectives:

- Initialize the Terraform working directory.
- Download the required AWS provider.
- Create or update the provider dependency lock file.
- Avoid initializing a remote state backend.

**Recorded result:** Terraform initialization completed successfully.

### 5.2 Terraform Formatting

Command:

```powershell
terraform fmt -check -recursive
```

Validation objectives:

- Confirm Terraform files follow standard formatting.
- Identify files requiring formatting changes.

**Recorded result:** Formatting validation completed successfully with no formatting changes required.

### 5.3 Terraform Configuration Validation

Command:

```powershell
terraform validate
```

Validation objectives:

- Confirm Terraform configuration syntax.
- Check resource and provider references.
- Identify internal configuration errors.

**Recorded result:**

```text
Success! The configuration is valid.
```

### 5.4 Validation Scope

Terraform initialization, formatting, and validation establish local configuration correctness.

They do not independently prove:

- AWS credentials are valid for deployment.
- Cross-account roles can be assumed.
- IAM permissions are sufficient.
- AWS APIs will accept every resource configuration.
- Resources can be created successfully.
- AWS service log delivery works.
- Runtime security behavior matches the intended design.

Terraform validation is therefore complemented by AWS-side inspection and controlled security tests.

## 6. IAM Template Validation

All 10 Project 05 IAM JSON templates were checked for valid JSON syntax and encoding.

Validation included:

- JSON parsing.
- File inventory.
- UTF-8 encoding checks.
- UTF-8 BOM checks.

Recorded validation output:

```text
ValidJson all True
NoUtf8Bom all True
Total JSON files: 10
```

**Recorded result:** All 10 IAM JSON files passed local syntax and encoding checks.

### 6.1 IAM Validation Scope

JSON validity does not prove that:

- AWS IAM accepts every policy statement.
- Every action is supported by the target service.
- Trust relationships work at runtime.
- Service principals can deliver logs.
- Cross-account role assumptions succeed.
- Effective permissions are limited to the intended resources.

AWS-side policy review, role assumption, and authorization testing are separate validation activities.

## 7. AWS Environment Discovery

### 7.1 Source Account Identity

The source account identity was inspected using AWS STS.

Expected identity:

```text
<DEPLOYMENT_PRINCIPAL_ARN>
```

The identity check establishes which AWS principal is executing the CLI commands.

Example:

```powershell
aws sts get-caller-identity
```

### 7.2 Organizations

The AWS Organizations inventory identified:

| Item | Value |
|---|---|
| Organization ID | `<ORGANIZATION_ID>` |
| Management account | `<SOURCE_ACCOUNT_ID>` |
| Target member account | `<ARCHIVE_ACCOUNT_ID>` |
| Target account membership | ACTIVE |

The account membership inventory establishes the organization relationship. It does not independently establish that every required AWS service is available or configured in the member account.

### 7.3 CloudTrail Discovery

Initial resource discovery identified:

- No configured CloudTrail trails.
- No CloudTrail Lake event data stores.

This inventory provides a baseline for the centralized CloudTrail architecture.

It is not a test of organization trail delivery or CloudTrail log integrity.

### 7.4 AWS Config Discovery

Initial resource discovery identified:

- No configuration recorders.
- No delivery channels.
- No active recorder status.
- No configuration rules in the inspected region.

This inventory provides a baseline for the AWS Config recording and delivery architecture.

### 7.5 Existing VPC Flow Logs

Two existing Flow Logs were identified for the Project 02 VPC.

| Flow Log ID | Destination | Status at discovery |
|---|---|---|
| `<EXISTING_FLOW_LOG_S3>` | Existing S3 bucket | ACTIVE |
| `<EXISTING_FLOW_LOG_CLOUDWATCH>` | Existing CloudWatch Logs group | ACTIVE |

Both existing destinations are preserved as part of the Project 05 integration design.

The centralized logging architecture must avoid disrupting these existing delivery configurations.

## 8. Infrastructure Validation Procedures

The following AWS CLI checks verify the archive infrastructure configuration.

### 8.1 Archive Bucket

Inspect the archive bucket:

```powershell
aws s3api head-bucket `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Verify the bucket account, region, and access configuration using the appropriate AWS account credentials.

### 8.2 S3 Public Access Block

```powershell
aws s3api get-public-access-block `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Expected configuration:

- BlockPublicAcls: `true`
- IgnorePublicAcls: `true`
- BlockPublicPolicy: `true`
- RestrictPublicBuckets: `true`

### 8.3 Bucket Ownership

```powershell
aws s3api get-bucket-ownership-controls `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Expected configuration:

```text
BucketOwnerEnforced
```

### 8.4 Versioning

```powershell
aws s3api get-bucket-versioning `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Expected configuration:

```text
Status: Enabled
```

### 8.5 Object Lock

```powershell
aws s3api get-object-lock-configuration `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Expected configuration:

- Object Lock enabled.
- Default retention of 30 days.
- Retention mode `GOVERNANCE`.

### 8.6 Default Encryption

```powershell
aws s3api get-bucket-encryption `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Expected configuration:

- SSE-KMS enabled.
- Designated archive customer-managed KMS key.
- S3 Bucket Keys enabled.

### 8.7 Bucket Policy

```powershell
aws s3api get-bucket-policy `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Review the policy for:

- Authorized AWS service delivery.
- Restricted cross-account replication permissions.
- Required TLS transport.
- Appropriate resource and prefix restrictions.
- Absence of unintended public access.

## 9. Cross-Account IAM Validation

The cross-account architecture uses dedicated Project 05 roles.

| Role | Account | Purpose |
|---|---|---|
| `Project05-DeploymentOperatorRole` | Source | Infrastructure deployment |
| `Project05-SecurityReaderRole` | Source | Authorized security reader access |
| `Project05-CentralizedLoggingRole` | Archive | Archive administration |
| `Project05-LogArchiveReadRole` | Archive | Restricted archive reading |
| `Project05-ConfigRecorderRole` | Source | AWS Config recording and delivery |
| `Project05-S3ReplicationRole` | Source | Cross-account S3 replication |

### 9.1 Trust Policy Review

Review each trust policy for:

- Expected trusted account and principal.
- Correct role ARN.
- Dedicated ExternalId conditions where applicable.
- No unintended wildcard principals.
- Appropriate service principals and source conditions.

ExternalId values must be supplied securely and must not be committed to the repository.

### 9.2 Role Assumption

Assume the appropriate source deployment role using the authorized identity:

```powershell
aws sts assume-role `
    --role-arn "arn:aws:iam::<SOURCE_ACCOUNT_ID>:role/Project05-DeploymentOperatorRole" `
    --role-session-name "Project05Validation"
```

Use the returned temporary credentials through a secure session mechanism.

The archive deployment role can then be assumed through the source role using its dedicated ExternalId.

### 9.3 Account Identity Verification

After assuming each role, run:

```powershell
aws sts get-caller-identity
```

Verify that the returned account and ARN match the intended role.

### 9.4 Authorization Tests

Verify that:

- Deployment operations are limited to approved resources.
- The archive reader can retrieve authorized log objects.
- The archive reader cannot administer archive resources.
- Unauthorized role assumptions are denied.
- Unapproved KMS operations are denied.
- Project 01 cross-account resources remain unchanged.

## 10. Log Delivery Validation

### 10.1 CloudTrail

Inspect the trail configuration:

```powershell
aws cloudtrail describe-trails `
    --region ap-southeast-1
```

Inspect trail status:

```powershell
aws cloudtrail get-trail-status `
    --name "<CLOUDTRAIL-TRAIL-ARN>" `
    --region ap-southeast-1
```

Validation criteria:

- Organization logging configuration is correct.
- Management event coverage is enabled.
- Log file validation is enabled.
- S3 delivery succeeds.
- KMS encryption works.
- Digest files are delivered.
- CloudTrail log integrity validation succeeds for the selected period.

Validate delivered log files:

```powershell
aws cloudtrail validate-logs `
    --trail-arn "<CLOUDTRAIL-TRAIL-ARN>" `
    --start-time "<START-TIME>" `
    --end-time "<END-TIME>" `
    --region ap-southeast-1
```

### 10.2 AWS Config

Inspect the recorder:

```powershell
aws configservice describe-configuration-recorders `
    --region ap-southeast-1
```

Inspect recorder status:

```powershell
aws configservice describe-configuration-recorder-status `
    --region ap-southeast-1
```

Inspect delivery channels:

```powershell
aws configservice describe-delivery-channels `
    --region ap-southeast-1
```

Validation criteria:

- Recorder exists.
- Recorder is recording.
- Delivery channel is configured.
- Recorder role has required permissions.
- Configuration history is delivered to the source staging bucket.
- S3 replication transfers the Config prefix to the archive bucket.
- Source and destination KMS permissions support encrypted replication.

### 10.3 VPC Flow Logs

Inspect existing and centralized Flow Logs:

```powershell
aws ec2 describe-flow-logs `
    --region ap-southeast-1
```

Validation criteria:

- Expected Flow Log resources exist.
- Delivery permissions are correct.
- Centralized delivery is operational.
- Expected objects arrive at the configured destination.
- Existing S3 and CloudWatch Logs destinations remain operational.

## 11. Security Control Testing

Use dedicated test identities and disposable test objects to validate security boundaries.

| Test | Expected result |
|---|---|
| Unauthorized S3 read | Access denied |
| Unauthorized S3 deletion | Denied by applicable controls |
| Object Lock retention verification | 30-day GOVERNANCE retention |
| Unauthorized retention modification | Denied |
| Unauthorized governance bypass | Denied |
| Unauthorized KMS decryption | Denied |
| Unauthorized key administration | Denied |
| Unauthorized role assumption | Denied |
| Public archive access | Not permitted |
| Non-TLS archive access | Denied |

### 11.1 Object Lock Test

Upload a disposable test object and inspect its retention:

```powershell
aws s3api get-object-retention `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --key "<TEST-OBJECT-KEY>" `
    --region ap-southeast-1
```

Attempt deletion using a restricted test identity.

Expected result: deletion is denied by IAM or the applicable Object Lock protection.

### 11.2 Governance Bypass Test

If governance bypass behavior requires validation, use a dedicated disposable object and an explicitly authorized test principal.

Verify that:

- A principal without bypass permission cannot bypass retention.
- Bypass permissions are restricted to authorized identities.
- Routine reader and deployment roles do not receive unnecessary bypass permissions.

### 11.3 KMS Authorization Test

Use a restricted test identity to attempt an unauthorized decrypt operation.

Expected result: the operation is denied by the applicable IAM and KMS key policies.

Do not disable or delete production encryption keys as part of this test.

## 12. Monitoring and Alerting Validation

Monitoring validation covers security events, delivery failures, archive administration, and encryption key changes.

| Test | Expected result |
|---|---|
| CloudTrail security event detection | Relevant event recorded |
| S3 archive event detection | Relevant activity detected |
| KMS administration detection | Sensitive operation detected |
| CloudWatch metric generation | Expected metric published |
| CloudWatch alarm | Expected state transition |
| SNS delivery | Notification received |
| AWS Config recorder monitoring | Recorder status visible |
| Log delivery failure detection | Failure is detectable |

### 12.1 CloudWatch Alarm Inspection

```powershell
aws cloudwatch describe-alarms `
    --region ap-southeast-1
```

Review the configured Project 05 alarm definitions, metric namespaces, thresholds, and actions.

### 12.2 SNS Subscription Inspection

```powershell
aws sns list-subscriptions `
    --region ap-southeast-1
```

Verify the intended notification endpoint and subscription confirmation.

### 12.3 S3 Data Event Coverage

S3 object-level access monitoring requires appropriate CloudTrail data event configuration.

Management events alone do not provide complete object-level access visibility.

Validate the event selectors and monitored archive resources.

## 13. Incident Response Validation

Controlled simulations can be used to evaluate investigation and response procedures.

Recommended scenarios:

1. Generate an unauthorized archive access attempt.
2. Generate a controlled Object Lock-protected deletion attempt.
3. Generate a controlled KMS permission failure.
4. Simulate a log delivery configuration error in a test environment.
5. Confirm CloudTrail records the relevant administrative events.
6. Confirm monitoring detects the selected events.
7. Execute the incident investigation procedure.
8. Preserve evidence and document findings.
9. Restore the test environment to its approved configuration.

### Expected Operational Outcome

The security operator should be able to:

- Identify the event.
- Determine the affected identity and resource.
- Review relevant audit records.
- Preserve evidence.
- Assess the scope and impact.
- Follow the documented response procedure.
- Restore the environment to its approved configuration.

## 14. Test Evidence Requirements

Evidence should be collected for each validation activity.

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

Evidence files must contain actual command output or test results. Expected output examples and test procedures must not be presented as executed results.

### 14.1 Evidence Handling

Before publishing evidence:

- Remove access keys and secret keys.
- Remove session tokens.
- Remove ExternalId values.
- Remove private credentials.
- Avoid publishing sensitive log contents.
- Review account-specific information.
- Never publish private keys or certificates.

Preserve original evidence securely and publish only sanitized copies.

## 15. Recorded Validation Results

The following results are supported by the local validation and AWS discovery records.

| Validation activity | Recorded result |
|---|---|
| Terraform initialization | Successful |
| Terraform formatting | Successful |
| Terraform configuration validation | Successful |
| IAM JSON syntax validation | All 10 files valid |
| IAM UTF-8 BOM validation | All 10 files passed |
| Source account identity discovery | Verified |
| Organizations discovery | Organization and account membership identified |
| CloudTrail resource discovery | Initial inventory completed |
| AWS Config resource discovery | Initial inventory completed |
| Existing VPC Flow Logs discovery | Two existing Flow Logs identified |

These results establish local configuration correctness and provide an inventory baseline for the centralized logging architecture.

They do not constitute proof of successful archive deployment, cross-account role assumption, end-to-end log delivery, Object Lock runtime behavior, KMS authorization, or monitoring notification delivery.

## 16. Security Assessment

Project 05 applies layered controls to centralized security logging and evidence preservation.

The validation approach addresses the following security areas:

| Security area | Validation focus |
|---|---|
| Infrastructure as Code | Terraform syntax, formatting, and configuration consistency |
| IAM | Policy structure, trust relationships, and effective permissions |
| Account isolation | Source and archive account boundaries |
| S3 security | Public access prevention, ownership, versioning, and bucket policies |
| Object Lock | Retention mode, duration, and deletion protection |
| KMS | Encryption configuration, key policies, and rotation |
| CloudTrail | Organization logging and digest validation |
| AWS Config | Recording, delivery, and replication |
| VPC Flow Logs | Delivery continuity and centralized visibility |
| Monitoring | Security event detection, alarms, and notifications |
| Incident response | Investigation, evidence preservation, and recovery |

The distinction between configuration validation and runtime validation is essential. Local validation establishes that the prepared configuration is internally consistent; AWS-side tests establish whether deployed controls behave as intended.

## 17. Conclusion

Project 05 establishes a centralized logging architecture supported by cross-account access controls, encrypted S3 storage, Object Lock retention, CloudTrail integrity validation, AWS Config delivery, VPC Flow Logs integration, and security monitoring.

Local Terraform validation completed successfully, and all 10 IAM JSON templates passed syntax and encoding checks. Source-account resource discovery also established the existing logging baseline.

The validation procedures in this report provide a consistent framework for inspecting AWS resource configurations, testing access boundaries, verifying log delivery, evaluating retention protections, and preserving security evidence.

Together, these validation practices support reliable centralized security visibility, stronger evidence preservation, and repeatable cloud security operations.