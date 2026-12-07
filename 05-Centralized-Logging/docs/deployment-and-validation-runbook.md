# Project 05 — Deployment and Validation Runbook

## 1. Purpose

This document defines the controlled deployment, configuration, and validation procedures for Project 05 — Secure Logging and Centralized Visibility.

The runbook covers source and archive account preparation, cross-account IAM access, centralized S3 archive deployment, AWS Config staging and replication, log-source integration, and security validation.

The deployment process is designed to minimize unintended changes to existing AWS infrastructure.

**Current deployment status:** Deferred. The target archive account has not completed AWS service activation. The procedures below describe the intended deployment process and are not evidence of completed deployment.

---

## 2. Environment and Account Details

| Setting | Value |
|---|---|
| Source account | `<SOURCE_ACCOUNT_ID>` |
| Target archive account | `<ARCHIVE_ACCOUNT_ID>` |
| AWS Region | `ap-southeast-1` |
| AWS Organizations ID | `<ORGANIZATION_ID>` |
| Source IAM user | `<DEPLOYMENT_IAM_USERNAME>` |
| Source deployment role | `Project05-DeploymentOperatorRole` |
| Archive deployment role | `Project05-CentralizedLoggingRole` |
| Source reader role | `Project05-SecurityReaderRole` |
| Archive reader role | `Project05-LogArchiveReadRole` |
| Config recorder role | `Project05-ConfigRecorderRole` |
| S3 replication role | `Project05-S3ReplicationRole` |

### Planned storage resources

| Resource | Planned name | Account |
|---|---|---|
| Central archive bucket | `<ARCHIVE_BUCKET_NAME>` | Archive |
| AWS Config staging bucket | `<CONFIG_STAGING_BUCKET_NAME>` | Source |
| Archive KMS alias | `alias/project05-centralized-log-archive` | Archive |
| Staging KMS alias | `alias/project05-config-staging` | Source |

These names are deployment configuration values, not evidence that the resources exist. S3 bucket names must be checked for global availability before deployment.

### Local Project Structure

```text
05-Centralized-Logging/
├── terraform/
│   ├── providers.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── kms.tf
│   ├── config-staging.tf
│   ├── s3-archive.tf
│   ├── s3-archive-policy.tf
│   ├── s3-replication.tf
│   ├── iam-config-recorder.tf
│   ├── terraform.tfvars.example
│   └── .terraform.lock.hcl
├── iam/
│   ├── archive-role-permissions.json
│   ├── centralized-logging-trust.json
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
- AWS KMS service availability in `ap-southeast-1`.
- IAM role administration.
- STS role assumption.
- Required regional service availability.
- Access through an authorized administrative identity.

The existing Project 01 cross-account role must remain unchanged.

### 3.2 Source Account Readiness

Verify:

- Source account identity.
- AWS Organizations membership.
- Existing CloudTrail configuration.
- Existing AWS Config configuration.
- Existing VPC Flow Logs configuration.
- Existing S3 buckets and their purposes.
- Existing KMS keys and their purposes.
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
- Use different ExternalIds for deployment and reader role trust relationships.
- Never commit credentials, temporary session tokens, or ExternalId values.
- Use only the authorized IAM identity.
- Do not use another IAM user's access keys.
- Review IAM trust and permission policies.
- Review the Terraform execution plan before applying changes.
- Confirm all configurable bucket names match the names referenced by the IAM policies.
- Keep Terraform state and plan files out of source control.

ExternalId values must be supplied securely at deployment time. Placeholder values in policy files are not usable deployment credentials.

---

## 4. Phase 1 — Source Account Verification

Confirm the active AWS identity:

```powershell
aws sts get-caller-identity
```

Expected source account:

```text
<SOURCE_ACCOUNT_ID>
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

List existing AWS Config delivery channels:

```powershell
aws configservice describe-delivery-channels `
    --region ap-southeast-1
```

List existing VPC Flow Logs:

```powershell
aws ec2 describe-flow-logs `
    --region ap-southeast-1 `
    --query "FlowLogs[].{FlowLogId:FlowLogId,ResourceId:ResourceId,Destination:LogDestination,Status:FlowLogStatus}" `
    --output table
```

Review existing S3 buckets:

```powershell
aws s3api list-buckets `
    --query "Buckets[].Name" `
    --output table
```

Review existing KMS aliases:

```powershell
aws kms list-aliases `
    --region ap-southeast-1
```

Review all existing destinations before making changes.

**Safety requirement:** Existing Flow Logs destinations must not be removed or replaced until a new destination has been deployed and independently validated.

Do not replace an existing AWS Config recorder or delivery channel without first reviewing its ownership, recording configuration, and delivery requirements.

---

## 5. Phase 2 — Target Account Verification

After target-account activation is explicitly authorized, verify the target account using its approved administrative role.

Confirm account identity:

```powershell
aws sts get-caller-identity
```

Expected target account:

```text
<ARCHIVE_ACCOUNT_ID>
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

`<DEPLOYMENT_PRINCIPAL_ARN>`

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

`arn:aws:iam::<SOURCE_ACCOUNT_ID>:role/Project05-DeploymentOperatorRole`

Use the unique Project 05 deployment ExternalId.

Attach the reviewed archive deployment permissions.

The archive role's S3 and KMS permissions must match the configured archive bucket name, archive key alias, and intended resource ARNs.

### 6.4 Archive Reader Role

Create:

`Project05-LogArchiveReadRole`

The archive role trust policy should permit only:

`arn:aws:iam::<SOURCE_ACCOUNT_ID>:role/Project05-SecurityReaderRole`

Use an ExternalId different from the deployment role's ExternalId.

Attach the restricted archive read permissions.

Replace the KMS key ID placeholder in the reader policy after the archive KMS key has been created. Do not commit the real key ID or other deployment secrets as credentials.

### 6.5 Config Recorder Role

Create:

`Project05-ConfigRecorderRole`

This role is trusted by AWS Config and uses the approved AWS Config service permissions.

The source account Terraform configuration manages this role.

The role requires the appropriate AWS Config managed policy and narrowly scoped access to the source Config staging bucket.

### 6.6 S3 Replication Role

Create:

`Project05-S3ReplicationRole`

This role is assumed by Amazon S3 for replication.

Its permissions must be limited to:

- Reading the source staging bucket's replication configuration.
- Reading the required source object versions and metadata.
- Decrypting source objects using the staging KMS key where required.
- Replicating objects and tags into the approved Config archive prefix.
- Encrypting replicated objects using the archive KMS key.

The archive bucket policy and KMS key policy must authorize the intended replication operations.

### 6.7 IAM Validation

Validate the trust relationships and attached policies.

Confirm:

- Authorized user can assume the source deployment role.
- Deployment role can assume the archive deployment role.
- Security reader role can assume the archive reader role.
- S3 can assume the replication role.
- AWS Config can assume the Config recorder role.
- Incorrect ExternalId values are rejected.
- Unapproved principals cannot assume the roles.
- Reader permissions do not grant archive administration.
- Replication permissions do not grant unrestricted archive access.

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
- Source-account Config staging S3 bucket.
- Source-account Config staging KMS key and alias.
- AWS Config recorder and delivery channel.
- Archive S3 bucket resources.
- Archive S3 bucket policy.
- Archive KMS key and alias.
- S3 SSE-KMS configuration.
- S3 cross-account replication role and policy.
- S3 replication configuration.
- Terraform variables and outputs.

**Important:** Terraform validation checks configuration structure and internal consistency. It does not verify AWS service readiness, IAM permissions, or actual resource delivery behavior.

Do not run `terraform plan` or `terraform apply` until target-account activation, deployment authorization, credentials, variables, and the final deployment method have been reviewed.

---

## 8. Phase 5 — Terraform Credential Chain

The intended Terraform authentication sequence is:

1. Authenticate using the authorized source-account identity.
2. Assume `Project05-DeploymentOperatorRole` in the source account.
3. Provide its temporary credentials to the Terraform process.
4. Allow the default AWS provider to operate in the source account.
5. Allow the `aws.archive` provider to assume `Project05-CentralizedLoggingRole`.
6. Verify the archive provider is authorized for account `<ARCHIVE_ACCOUNT_ID>`.

The archive provider is restricted using:

`allowed_account_ids = [var.archive_account_id]`

The source provider is restricted using:

`allowed_account_ids = [var.source_account_id]`

The archive provider does not automatically perform the initial source-account role assumption. The Terraform process must already have source-account credentials for `Project05-DeploymentOperatorRole` before the archive provider assumes the target role.

The archive provider uses the configured archive role ARN and `var.archive_external_id`.

The ExternalId supplied to Terraform must match the value configured in the archive role trust policy. The reader ExternalId must remain separate.

Temporary credentials and ExternalId values must be handled securely and must not be written into source files or Git.

---

## 9. Phase 6 — Source AWS Config Staging Deployment

AWS Config does not deliver directly to the final archive bucket in this design.

The intended delivery path is:

```text
AWS Config
    |
    v
Source-account Config staging S3 bucket
    |
    | Same-region, cross-account S3 replication
    v
Archive-account S3 bucket
    |
    v
AWSLogs/<source-account-id>/Config/
```

### 9.1 Staging Bucket

The planned source staging bucket is:

`<CONFIG_STAGING_BUCKET_NAME>`

Before deployment, verify that the name is globally available.

The staging bucket must have:

- Public access blocked.
- Bucket-owner-enforced ownership.
- Versioning enabled.
- SSE-KMS encryption using the dedicated staging KMS key.
- A restricted bucket policy allowing the intended AWS Config delivery.
- TLS-only access.

The staging bucket intentionally does not use S3 Object Lock. Object Lock is configured on the destination archive bucket.

### 9.2 Staging KMS Key

Create the dedicated source-account KMS key and alias:

`alias/project05-config-staging`

Verify:

- Automatic key rotation is enabled.
- The key policy allows the AWS Config service to use the key as required.
- The policy is restricted to the source account and intended Config service context.
- The staging bucket uses the expected key.
- The key is protected by Terraform lifecycle protection.

### 9.3 Config Recorder and Delivery Channel

Create the dedicated Config recorder IAM role:

`Project05-ConfigRecorderRole`

Configure the recorder and delivery channel to use the staging bucket and staging KMS key.

The intended deployment order is:

1. Create the Config recorder IAM role and permissions.
2. Create the staging KMS key and alias.
3. Create the staging bucket and security configuration.
4. Apply the staging bucket policy.
5. Create the AWS Config recorder.
6. Create the AWS Config delivery channel.
7. Enable the recorder.

Do not enable the recorder before its delivery channel and required bucket permissions are ready.

### 9.4 Staging Validation

Verify the recorder:

```powershell
aws configservice describe-configuration-recorders `
    --region ap-southeast-1
```

Verify recorder status:

```powershell
aws configservice describe-configuration-recorder-status `
    --region ap-southeast-1
```

Verify delivery channel:

```powershell
aws configservice describe-delivery-channels `
    --region ap-southeast-1
```

Verify staging bucket versioning:

```powershell
aws s3api get-bucket-versioning `
    --bucket "<CONFIG_STAGING_BUCKET_NAME>" `
    --region ap-southeast-1
```

Verify staging bucket encryption:

```powershell
aws s3api get-bucket-encryption `
    --bucket "<CONFIG_STAGING_BUCKET_NAME>" `
    --region ap-southeast-1
```

Verify the staging key rotation status using its deployed key ID:

```powershell
aws kms get-key-rotation-status `
    --key-id "<STAGING-KMS-KEY-ID>" `
    --region ap-southeast-1
```

Confirm that AWS Config objects are being delivered to the expected source-account staging prefix.

Do not proceed to replication acceptance until source delivery is verified.

---

## 10. Phase 7 — Archive Storage Deployment

The planned archive bucket is:

`<ARCHIVE_BUCKET_NAME>`

Before deployment, verify that the name is globally available.

The archive bucket must be configured with:

- Object Lock enabled at bucket creation.
- Versioning enabled.
- Public access blocked.
- Bucket-owner-enforced ownership.
- SSE-KMS encryption.
- Restricted bucket policy.
- TLS-only access.
- Terraform lifecycle protection against accidental destruction.

### Object Lock Bootstrap Consideration

If the bucket is created through a controlled bootstrap process rather than Terraform, it must be created with the required Object Lock capability.

If Terraform will manage an existing bucket, import the bucket into Terraform state before allowing Terraform to manage it.

Do not allow Terraform to attempt to create a duplicate bucket.

The final deployment method must be reviewed before execution.

### Retention Configuration

Default retention:

- 30 days.
- GOVERNANCE mode.

This is the current testing configuration. It is not a general recommendation for enterprise or regulated log retention.

Validate the actual Object Lock configuration after deployment.

---

## 11. Phase 8 — KMS Deployment and Validation

Create a dedicated customer-managed KMS key in the archive account.

The intended archive key configuration includes:

- Automatic key rotation.
- Dedicated alias.
- Restricted key policy.
- S3 encryption integration.
- CloudTrail delivery permissions.
- VPC Flow Logs delivery permissions when centralized delivery is implemented.
- S3 replication permissions for AWS Config objects.
- Restricted reader decrypt access through the intended S3 access path.

AWS Config uses the source staging KMS key for initial delivery. The S3 replication role uses the archive KMS key to encrypt replicated objects in the destination bucket.

After deployment, verify archive aliases:

```powershell
aws kms list-aliases `
    --region ap-southeast-1
```

Retrieve the key rotation status using the deployed archive key ID:

```powershell
aws kms get-key-rotation-status `
    --key-id "<ARCHIVE-KMS-KEY-ID>" `
    --region ap-southeast-1
```

Verify the key policy:

```powershell
aws kms get-key-policy `
    --key-id "<ARCHIVE-KMS-KEY-ID>" `
    --policy-name default `
    --region ap-southeast-1
```

Verify the staging key separately using its deployed key ID.

Do not disable or schedule deletion of a key while archived objects depend on it.

---

## 12. Phase 9 — AWS Config Cross-Account Replication

The AWS Config staging bucket and archive bucket use same-region, cross-account S3 replication.

This is not cross-region replication.

### 12.1 Replication Configuration

The intended replication configuration includes:

- Source bucket: source-account Config staging bucket.
- Destination bucket: archive-account S3 bucket.
- Region: `ap-southeast-1` for both buckets.
- Replication prefix: `AWSLogs/<source-account-id>/Config/`.
- Replication role: `Project05-S3ReplicationRole`.
- Destination encryption: archive KMS key.
- Replicated object tags: permitted by the replication policy.
- Delete marker replication: disabled.

The replication configuration must depend on source and destination versioning, the replication role, and the required permissions.

### 12.2 Replication Validation

Inspect the source bucket replication configuration:

```powershell
aws s3api get-bucket-replication `
    --bucket "<CONFIG_STAGING_BUCKET_NAME>" `
    --region ap-southeast-1
```

Confirm the configuration identifies the expected destination bucket, replication role, prefix filter, and KMS-encrypted object handling.

Verify that the replication role has only the permissions required for the selected source and destination prefixes.

After AWS Config has delivered test objects to the staging bucket:

1. Identify a newly delivered Config object.
2. Confirm the object is within the intended source prefix.
3. Confirm the object is replicated to the archive bucket.
4. Confirm the destination object is encrypted with the archive KMS key.
5. Confirm the destination object has the expected retention configuration.
6. Review replication status and investigate failures.
7. Confirm delete markers are not replicated under the selected configuration.

Do not treat the existence of a replication configuration as proof that objects have replicated successfully. Validate actual destination objects.

---

## 13. Phase 10 — Log Source Integration

### 13.1 AWS CloudTrail

Configure organization-level CloudTrail logging.

CloudTrail is intended to deliver directly to the centralized archive.

Validate:

- Trail configuration.
- Organization trail status.
- S3 bucket permissions.
- KMS permissions.
- Successful log delivery.
- CloudTrail log file integrity validation where enabled.

Do not create a duplicate organization trail without reviewing the existing organization configuration and event coverage.

### 13.2 AWS Config

AWS Config uses the staging and replication workflow described in Phases 6 and 9.

Validate:

- Recorder configuration.
- Recorder IAM role.
- Delivery channel.
- Staging bucket permissions.
- Staging KMS permissions.
- Successful source delivery.
- S3 replication configuration.
- Successful destination replication.
- Archive KMS encryption.
- Archive Object Lock retention.

The staging bucket is an intermediate delivery location, not the final archive.

### 13.3 VPC Flow Logs

Centralized S3 delivery for the selected VPC is a planned integration.

The archive bucket policy includes the intended delivery permissions, but actual Flow Logs delivery must be separately configured and validated.

Existing Flow Logs destinations must remain intact during preparation and migration.

Validate the new destination before considering any change to existing configurations.

Confirm objects arrive in the intended archive prefix and that encryption and access controls are correct.

Do not delete or replace the existing S3 or CloudWatch Logs destinations as part of this deployment without a separate approved change.

---

## 14. Phase 11 — Monitoring and Alerting

Implement monitoring for relevant security and operational conditions.

Planned monitoring scenarios include:

- CloudTrail delivery failures.
- AWS Config delivery failures.
- S3 replication failures.
- VPC Flow Logs delivery failures.
- Unauthorized archive access.
- S3 bucket policy changes.
- Attempts to modify archive protection settings.
- KMS key policy changes.
- Unexpected deletion attempts.

CloudWatch metrics, alarms, and notifications must be tested after implementation.

Monitoring resources are not yet implemented in the current Terraform configuration.

---

## 15. Phase 12 — Functional Security Testing

The following tests are required after deployment.

### IAM Tests

- Authorized deployment role assumption succeeds.
- Unauthorized role assumption fails.
- Incorrect ExternalId assumption fails.
- Archive reader cannot modify archive infrastructure.
- Reader can access only approved log prefixes.
- S3 can assume the replication role.
- AWS Config can assume the recorder role.

### S3 Tests

- Public access is blocked.
- Anonymous access is denied.
- Unapproved principals cannot read objects.
- Versioning is enabled on both staging and archive buckets.
- Object Lock is enabled on the archive bucket.
- Default archive retention is configured.
- Staging bucket does not have Object Lock enabled.
- Default encryption uses the expected SSE-KMS key.
- Insecure transport is denied.
- Replication is restricted to the intended Config prefix.

### KMS Tests

- Archive key rotation is enabled.
- Staging key rotation is enabled.
- Authorized services can use the appropriate key.
- Replication can decrypt source objects and encrypt destination objects.
- Archive reader can decrypt approved objects through the intended S3 access path.
- Unauthorized principals cannot decrypt archive objects.

### Log Delivery Tests

- CloudTrail logs arrive in the archive.
- AWS Config logs arrive in the staging bucket.
- AWS Config objects replicate to the archive.
- VPC Flow Logs arrive after centralized delivery is implemented.
- Expected account, organization, and Config prefixes are present.
- Log delivery and replication errors are investigated.

### Integrity and Retention Tests

- CloudTrail log file integrity validation succeeds where enabled.
- Object versions are retained as configured.
- Governance retention bypass is restricted to authorized principals.
- Archived log objects remain readable to approved investigators.
- The archive KMS key remains enabled and available.

---

## 16. Phase 13 — Evidence Collection

Collect evidence after each deployment and validation phase.

### CLI Evidence

Examples include:

- Account identity verification.
- IAM role and trust policy verification.
- S3 bucket configuration.
- S3 encryption configuration.
- S3 versioning configuration.
- S3 Object Lock configuration.
- S3 replication configuration and object status.
- KMS key and rotation configuration.
- CloudTrail trail configuration.
- AWS Config recorder and delivery channel status.
- VPC Flow Logs configuration.
- CloudWatch alarms.
- Security test results.

### Screenshot Evidence

Capture relevant AWS Console pages showing:

- Account separation.
- S3 archive security settings.
- Staging bucket configuration.
- Object Lock configuration.
- S3 replication configuration.
- KMS key configuration.
- IAM role trust relationships.
- CloudTrail configuration.
- AWS Config configuration.
- Monitoring and alarms.

Screenshots must not expose credentials, access keys, session tokens, real ExternalId values, or sensitive account access details.

Do not label planned or untested configurations as successful evidence.

---

## 17. Deployment Rollback and Safety

The archive is intended to preserve security evidence. Destructive rollback operations must therefore be carefully controlled.

Before any resource modification:

1. Review the Terraform plan.
2. Identify replacements and deletions.
3. Check whether the affected resource contains retained log objects.
4. Confirm Object Lock implications.
5. Preserve existing Flow Logs destinations.
6. Preserve existing Terraform state storage.
7. Avoid deleting archive data or encryption keys.
8. Review S3 replication status before changing replication configuration.
9. Confirm whether source staging objects are still required for recovery or investigation.

The archive S3 bucket and KMS key use Terraform lifecycle protection in the current configuration.

The staging bucket and staging KMS key also use lifecycle protection.

Do not remove lifecycle protections simply to make a deployment or destroy operation succeed.

Object Lock retention and KMS key dependencies may prevent or complicate rollback. Plan any recovery procedure before deployment.

---

## 18. Final Deployment Acceptance Criteria

Project 05 must not be marked operationally complete until:

- The archive account is operational.
- Cross-account IAM roles are deployed and validated.
- S3 archive protections are verified.
- Source Config staging bucket protections are verified.
- Staging and archive KMS encryption are verified.
- AWS Config delivery to staging is successful.
- Same-region cross-account replication is successful.
- Replicated Config objects are verified in the archive.
- CloudTrail delivery is successful.
- VPC Flow Logs delivery is successful or its planned status is explicitly documented.
- Reader access restrictions are tested.
- Monitoring and alerting are validated.
- Retention and integrity controls are tested.
- CLI evidence and screenshots are collected.
- Documentation is finalized.
- All project files and evidence are published to the central GitHub repository.

**Current result:** Deployment procedures documented. AWS implementation remains deferred pending target-account activation and explicit authorization.