# Project 05 — Deployment and Validation Runbook

## 1. Purpose

This document defines the deployment, configuration, and validation procedures for Project 05 — Secure Logging and Centralized Visibility.

The runbook provides a controlled sequence for preparing AWS accounts, configuring cross-account IAM access, deploying the centralized archive, integrating log sources, and validating security controls.

The deployment process is designed to minimize unintended changes to existing AWS infrastructure.

**Current deployment status:** Deferred. The target archive account has not completed AWS service activation. The procedures below describe the intended deployment process and are not evidence of completed deployment.

---

## 2. Environment and Account Details

| Setting | Value |
|---|---|
| Source account | `366554472163` |
| Target archive account | `666102402326` |
| AWS Region | `ap-southeast-1` |
| AWS Organizations ID | `o-vdb7sab3n4` |
| Source IAM user | `inno-bryan` |
| Source deployment role | `Project05-DeploymentOperatorRole` |
| Archive deployment role | `Project05-CentralizedLoggingRole` |
| Source reader role | `Project05-SecurityReaderRole` |
| Archive reader role | `Project05-LogArchiveReadRole` |
| Config recorder role | `Project05-ConfigRecorderRole` |

### Local Project Structure

```text
05-Centralized-Logging/
├── terraform/
│   ├── providers.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── kms.tf
│   ├── s3-archive.tf
│   ├── s3-archive-policy.tf
│   ├── iam-config-recorder.tf
│   ├── terraform.tfvars.example
│   └── .terraform.lock.hcl
├── iam/
│   ├── archive-role-permissions.json
│   ├── centralized-logging-trust.json
│   ├── config-recorder-s3-permissions.json
│   ├── config-recorder-trust.json
│   ├── deployment-operator-permissions.json
│   ├── deployment-operator-trust.json
│   ├── log-archive-reader-permissions.json
│   ├── log-archive-reader-trust.json
│   ├── security-reader-permissions.json
│   ├── security-reader-trust.json
│   └── user-assume-project05-roles.json
├── docs/
├── scripts/
└── evidence/
    ├── cli/
    └── screenshots/
```

---

## 3. Deployment Prerequisites

Before beginning deployment, verify the following requirements.

### 3.1 Target Account Readiness

The target account must complete AWS account setup and be able to use the required services.

At minimum, verify:

- AWS S3 service availability.
- AWS KMS service availability.
- IAM role administration.
- STS role assumption.
- Required AWS regional service availability.

The account must be accessible through an authorized administrative identity.

The existing Project 01 cross-account role must remain unchanged.

### 3.2 Source Account Readiness

Verify:

- Source account identity.
- AWS Organizations membership.
- Existing CloudTrail configuration.
- Existing AWS Config configuration.
- Existing VPC Flow Logs configuration.
- Existing S3 buckets and their purposes.
- IAM permissions required for Project 05 deployment.

### 3.3 Local Tools

The deployment workstation uses:

- Windows 11.
- PowerShell.
- AWS CLI.
- Terraform.
- Git.

The Terraform provider version is controlled through `.terraform.lock.hcl`.

### 3.4 Security Requirements

Before deployment:

- Generate unique Project 05 ExternalId values.
- Never reuse Project 01 ExternalId values.
- Never commit credentials or temporary session tokens.
- Use only the authorized IAM identity.
- Do not use another IAM user's access keys.
- Review IAM trust and permission policies.
- Review the Terraform execution plan before applying changes.

---

## 4. Phase 1 — Source Account Verification

Confirm the active AWS identity:

```powershell
aws sts get-caller-identity
```

Expected source account:

```text
366554472163
```

Confirm the configured region:

```powershell
aws configure get region
```

Expected region:

```text
ap-southeast-1
```

List existing CloudTrail trails:

```powershell
aws cloudtrail describe-trails `
    --include-shadow-trails `
    --region ap-southeast-1
```

List AWS Config recorders:

```powershell
aws configservice describe-configuration-recorders `
    --region ap-southeast-1
```

List existing VPC Flow Logs:

```powershell
aws ec2 describe-flow-logs `
    --region ap-southeast-1 `
    --query "FlowLogs[].{FlowLogId:FlowLogId,ResourceId:ResourceId,Destination:LogDestination,Status:FlowLogStatus}" `
    --output table
```

Review all existing destinations before making changes.

**Safety requirement:** Existing Flow Logs destinations must not be removed or replaced until a new destination has been deployed and independently validated.

---

## 5. Phase 2 — Target Account Verification

After target-account activation is explicitly authorized, verify the target account using its approved administrative role.

Confirm account identity:

```powershell
aws sts get-caller-identity
```

Expected target account:

```text
666102402326
```

Verify S3 service access:

```powershell
aws s3api list-buckets `
    --region ap-southeast-1
```

Verify KMS service access:

```powershell
aws kms list-aliases `
    --region ap-southeast-1
```

If service activation errors remain, stop deployment.

Do not attempt Terraform deployment until the target account can access the required AWS services.

---

## 6. Phase 3 — Cross-Account IAM Bootstrap

The source and target account roles must be created before Terraform can use the archive provider.

### 6.1 Source Deployment Operator Role

Create:

`Project05-DeploymentOperatorRole`

The role trust policy should permit the authorized IAM user:

`arn:aws:iam::366554472163:user/inno-bryan`

Attach the reviewed Project 05 deployment permissions.

The role is intended to manage the source-side AWS Config recorder IAM role and assume the archive deployment role.

### 6.2 Source Security Reader Role

Create:

`Project05-SecurityReaderRole`

The role trust policy should permit the authorized IAM user.

Attach the restricted permission to assume the archive reader role.

### 6.3 Archive Deployment Role

Create:

`Project05-CentralizedLoggingRole`

The archive role trust policy should permit only:

`arn:aws:iam::366554472163:role/Project05-DeploymentOperatorRole`

Use the unique Project 05 deployment ExternalId.

Attach the reviewed archive deployment permissions.

### 6.4 Archive Reader Role

Create:

`Project05-LogArchiveReadRole`

The archive role trust policy should permit only:

`arn:aws:iam::366554472163:role/Project05-SecurityReaderRole`

Use a different ExternalId from the deployment role.

Attach the restricted archive read permissions.

### 6.5 Config Recorder Role

Create:

`Project05-ConfigRecorderRole`

This role is trusted by AWS Config and uses the approved AWS Config service permissions.

The source account Terraform configuration manages this role.

### 6.6 IAM Validation

Validate the trust relationships and attached policies.

Confirm:

- Authorized user can assume the source deployment role.
- Deployment role can assume the archive deployment role.
- Security reader role can assume the archive reader role.
- Incorrect ExternalId values are rejected.
- Unapproved principals cannot assume the roles.
- Reader permissions do not grant archive administration.

Do not reuse Project 01 IAM roles or modify their trust relationships.

---

## 7. Phase 4 — Terraform Preparation

Navigate to the Terraform directory:

```powershell
Set-Location ".\05-Centralized-Logging\terraform"
```

Initialize Terraform without configuring a remote backend:

```powershell
terraform init -backend=false
```

Format the configuration:

```powershell
terraform fmt -recursive
```

Check formatting:

```powershell
terraform fmt -check -recursive
```

Validate the Terraform configuration:

```powershell
terraform validate
```

Review the Terraform files:

```powershell
Get-ChildItem -Filter "*.tf" -File
```

The current Terraform foundation contains:

- Source-account Config recorder IAM role resources.
- Archive S3 bucket resources.
- S3 archive bucket policy.
- KMS key and alias.
- S3 SSE-KMS configuration.
- Terraform variables and outputs.

**Important:** Terraform validation checks configuration structure and internal consistency. It does not verify AWS service readiness, IAM permissions, or actual resource delivery behavior.

---

## 8. Phase 5 — Terraform Credential Chain

The intended Terraform authentication sequence is:

1. Assume `Project05-DeploymentOperatorRole` in the source account.
2. Provide its temporary credentials to the Terraform process.
3. Allow the default AWS provider to operate in the source account.
4. Allow the `aws.archive` provider to assume `Project05-CentralizedLoggingRole`.
5. Verify the archive provider is authorized for account `666102402326`.

The archive provider is restricted using:

`allowed_account_ids = [var.archive_account_id]`

The source provider is restricted using:

`allowed_account_ids = [var.source_account_id]`

Temporary credentials must be handled securely and must not be written into source files or Git.

---

## 9. Phase 6 — Archive Storage Deployment

The planned archive bucket is:

`centralized-security-log-archive-366554472163-666102402326`

Before deployment, verify that the name is globally available.

The archive bucket must be configured with:

- Object Lock enabled.
- Versioning enabled.
- Public access blocked.
- Bucket-owner-enforced ownership.
- SSE-KMS encryption.
- Restricted bucket policy.
- TLS-only access.

### Object Lock Bootstrap Consideration

If the bucket is created through a controlled bootstrap process rather than Terraform, it must be created with the required Object Lock capability.

If Terraform will manage an existing bucket, import the bucket into Terraform state before allowing Terraform to manage it.

Do not allow Terraform to attempt to create a duplicate bucket.

The final deployment method must be reviewed before execution.

### Retention Configuration

Default retention:

- 30 days.
- GOVERNANCE mode.

Validate the actual retention configuration after deployment.

---

## 10. Phase 7 — KMS Deployment

Create a dedicated customer-managed KMS key in the archive account.

The intended key configuration includes:

- Automatic key rotation.
- Dedicated alias.
- Restricted key policy.
- S3 encryption integration.
- CloudTrail delivery permissions.
- VPC Flow Logs delivery permissions.
- AWS Config delivery permissions.
- Restricted reader decrypt access.

After deployment, verify:

```powershell
aws kms list-aliases `
    --region ap-southeast-1
```

Retrieve the key rotation status using the deployed key ID:

```powershell
aws kms get-key-rotation-status `
    --key-id "<KMS-KEY-ID>" `
    --region ap-southeast-1
```

Verify the key policy:

```powershell
aws kms get-key-policy `
    --key-id "<KMS-KEY-ID>" `
    --policy-name default `
    --region ap-southeast-1
```

---

## 11. Phase 8 — Log Source Integration

### 11.1 AWS CloudTrail

Configure organization-level CloudTrail logging.

The trail must deliver logs to the centralized archive.

Validate:

- Trail configuration.
- Organization trail status.
- S3 bucket permissions.
- KMS permissions.
- Successful log delivery.
- CloudTrail log file integrity validation.

### 11.2 AWS Config

Configure:

- AWS Config recorder.
- Dedicated recorder IAM role.
- Delivery channel.
- Centralized S3 destination.
- Required encryption permissions.

Validate recorder status:

```powershell
aws configservice describe-configuration-recorder-status `
    --region ap-southeast-1
```

Validate delivery channel configuration:

```powershell
aws configservice describe-delivery-channels `
    --region ap-southeast-1
```

### 11.3 VPC Flow Logs

Configure centralized S3 delivery for the selected VPC.

Existing Flow Logs destinations must remain intact during migration.

Validate the new destination before considering any change to existing configurations.

Review delivery status and confirm objects arrive in the intended archive prefix.

---

## 12. Phase 9 — Monitoring and Alerting

Implement monitoring for relevant security and operational conditions.

Planned monitoring scenarios include:

- CloudTrail delivery failures.
- AWS Config delivery failures.
- VPC Flow Logs delivery failures.
- Unauthorized archive access.
- S3 bucket policy changes.
- Attempts to modify archive protection settings.
- KMS key policy changes.
- Unexpected deletion attempts.

CloudWatch metrics, alarms, and notifications must be tested after implementation.

Monitoring resources are not yet implemented in the current Terraform configuration.

---

## 13. Phase 10 — Functional Security Testing

The following tests are required after deployment.

### IAM Tests

- Authorized deployment role assumption succeeds.
- Unauthorized role assumption fails.
- Incorrect ExternalId assumption fails.
- Archive reader cannot modify archive infrastructure.
- Reader can access only approved log prefixes.

### S3 Tests

- Public access is blocked.
- Anonymous access is denied.
- Unapproved principals cannot read objects.
- Versioning is enabled.
- Object Lock retention is configured.
- Default encryption uses SSE-KMS.
- Insecure transport is denied.

### KMS Tests

- Key rotation is enabled.
- Authorized services can use the key.
- Archive reader can decrypt approved objects through S3.
- Unauthorized principals cannot decrypt archive objects.

### Log Delivery Tests

- CloudTrail logs arrive.
- AWS Config logs arrive.
- VPC Flow Logs arrive.
- Expected account and organization prefixes are present.
- Log delivery errors are investigated.

### Integrity and Retention Tests

- CloudTrail log file integrity validation succeeds where enabled.
- Object versions are retained as configured.
- Governance retention bypass is restricted to authorized principals.
- Archived log objects remain readable to approved investigators.

---

## 14. Phase 11 — Evidence Collection

Collect evidence after each deployment and validation phase.

### CLI Evidence

Examples include:

- Account identity verification.
- IAM role and trust policy verification.
- S3 bucket configuration.
- S3 encryption configuration.
- S3 Object Lock configuration.
- KMS key and rotation configuration.
- CloudTrail trail configuration.
- AWS Config recorder status.
- VPC Flow Logs configuration.
- CloudWatch alarms.
- Security test results.

### Screenshot Evidence

Capture relevant AWS Console pages showing:

- Account separation.
- S3 archive security settings.
- Object Lock configuration.
- KMS key configuration.
- IAM role trust relationships.
- CloudTrail configuration.
- AWS Config configuration.
- Monitoring and alarms.

Screenshots must not expose credentials, access keys, session tokens, or real ExternalId values.

---

## 15. Deployment Rollback and Safety

The archive is intended to preserve security evidence. Destructive rollback operations must therefore be carefully controlled.

Before any resource modification:

1. Review the Terraform plan.
2. Identify replacements and deletions.
3. Check whether the affected resource contains retained log objects.
4. Confirm Object Lock implications.
5. Preserve existing Flow Logs destinations.
6. Preserve existing Terraform state storage.
7. Avoid deleting archive data or encryption keys.

The archive S3 bucket and KMS key use Terraform lifecycle protection in the current configuration.

Do not remove lifecycle protections simply to make a deployment or destroy operation succeed.

---

## 16. Final Deployment Acceptance Criteria

Project 05 must not be marked operationally complete until:

- The archive account is operational.
- Cross-account IAM roles are deployed and validated.
- S3 archive protections are verified.
- KMS encryption is verified.
- CloudTrail delivery is successful.
- AWS Config delivery is successful.
- VPC Flow Logs delivery is successful.
- Reader access restrictions are tested.
- Monitoring and alerting are validated.
- Retention and integrity controls are tested.
- CLI evidence and screenshots are collected.
- Documentation is finalized.
- All project files and evidence are published to the central GitHub repository.

**Current result:** Deployment procedures documented. AWS implementation remains deferred pending target-account activation and explicit authorization.