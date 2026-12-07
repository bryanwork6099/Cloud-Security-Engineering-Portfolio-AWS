# Project 05 — Log Integrity and Retention

## 1. Purpose

This document describes the log integrity, retention, and evidence preservation strategy for Project 05 — Secure Logging and Centralized Visibility.

The objective is to protect centralized security logs from unauthorized modification and deletion while maintaining reliable evidence for security investigations, auditing, and incident response.

The design uses multiple AWS security controls:

- Amazon S3 Versioning.
- Amazon S3 Object Lock.
- AWS KMS encryption.
- Restricted S3 bucket policies.
- CloudTrail log file integrity validation.
- Least-privilege IAM permissions.
- Controlled log retention.

**Implementation status:** Retention and integrity controls have been designed and partially prepared in Terraform. The archive account has not been activated for deployment. No Project 05 archive objects currently exist as a result of this project.

---

## 2. Log Integrity Objectives

Centralized security logs provide important evidence of AWS activity, network communications, and resource configuration changes.

The integrity strategy aims to:

1. Prevent unauthorized modification of archived log objects.
2. Reduce the risk of premature deletion.
3. Preserve previous object versions.
4. Encrypt archived log data.
5. Support verification of CloudTrail log file integrity.
6. Restrict archive administration.
7. Preserve logs for security investigations.
8. Maintain a controlled retention policy.

No single control provides complete protection. The architecture combines storage, identity, encryption, and integrity mechanisms.

---

## 3. S3 Versioning

Amazon S3 Versioning is planned for the centralized archive bucket.

Versioning preserves multiple versions of an object when an object with the same key is uploaded again.

### Security Benefits

- Preserves previous object versions.
- Provides recovery options for overwritten objects.
- Helps identify changes to archived objects.
- Supports additional protection when combined with Object Lock.

### Limitation

Versioning alone does not prevent deletion.

A sufficiently privileged principal can permanently delete object versions unless additional retention protections apply.

Therefore, Versioning is combined with S3 Object Lock.

### Planned Configuration

| Setting | Value |
|---|---|
| Service | Amazon S3 |
| Versioning | Enabled |
| Bucket | Project 05 centralized archive |
| Ownership | BucketOwnerEnforced |

---

## 4. S3 Object Lock

S3 Object Lock is designed to provide WORM-style protection for archived object versions.

WORM means Write Once, Read Many.

Object Lock helps prevent protected object versions from being deleted or modified during their retention period.

### 4.1 Selected Retention Configuration

| Setting | Planned value |
|---|---|
| Object Lock | Enabled |
| Default retention | 30 days |
| Retention mode | GOVERNANCE |
| Scope | Archived object versions |

The project uses GOVERNANCE mode for testing purposes.

### 4.2 GOVERNANCE Mode

GOVERNANCE mode protects retained object versions from ordinary deletion or alteration.

However, authorized principals with the required permissions can bypass governance retention when explicitly requesting a bypass.

This provides flexibility for controlled testing and administration.

### 4.3 COMPLIANCE Mode

COMPLIANCE mode provides stronger retention protection.

During the retention period, an object version cannot be overwritten or deleted, including by the account root user.

The retention period cannot be shortened or bypassed.

COMPLIANCE mode is not selected for the current testing configuration.

### 4.4 Important Security Considerations

Object Lock does not protect every aspect of the archive environment.

It does not automatically prevent:

- Modification of unrelated bucket configuration.
- Modification of IAM policies by sufficiently privileged administrators.
- Changes to external monitoring systems.
- Deletion of the entire AWS account.
- Unauthorized access through incorrectly configured permissions.

Therefore, Object Lock must be combined with restricted IAM roles, bucket policies, encryption, and monitoring.

---

## 5. Default Retention Configuration

The Terraform configuration defines:

```hcl
object_lock_retention_days = 30
object_lock_mode           = "GOVERNANCE"
```

The S3 Object Lock configuration applies the default retention period to newly uploaded objects.

The retention period begins when the object version is created.

The default retention setting does not retroactively establish retention for every object version that existed before the configuration was applied.

Existing object versions must be reviewed separately if the archive is populated before retention configuration is finalized.

---

## 6. AWS KMS Encryption

The archive is designed to use server-side encryption with AWS KMS.

Planned encryption configuration:

- Customer-managed KMS key.
- Dedicated Project 05 key alias.
- Automatic key rotation.
- S3 default SSE-KMS encryption.
- S3 Bucket Keys enabled.

### Security Benefits

- Protects log data at rest.
- Provides centralized key administration.
- Restricts decryption through IAM and KMS key policies.
- Allows approved security readers to decrypt authorized archive objects.
- Supports auditability of key usage through AWS logging services.

### Key Protection

The KMS key is protected through:

- Restricted key policy.
- Limited key administration.
- Dedicated archive reader permissions.
- Controlled key deletion scheduling.
- Automatic key rotation.

The KMS key must not be deleted while archived objects still depend on it.

Deleting or disabling the key can make encrypted log data inaccessible.

---

## 7. CloudTrail Log File Integrity Validation

AWS CloudTrail supports log file integrity validation using digest files.

CloudTrail digest files contain information that allows verification of delivered log files.

The validation process uses cryptographic hashing and digital signatures to help detect whether log files have been modified or deleted after delivery.

### 7.1 Purpose

CloudTrail log file integrity validation helps establish confidence in the authenticity and integrity of delivered CloudTrail log files.

It is useful for:

- Security investigations.
- Audit evidence.
- Detecting unexpected modification.
- Detecting missing log files.
- Supporting forensic review.

### 7.2 Planned Configuration

The intended CloudTrail trail should enable log file validation.

The relevant trail configuration setting is:

```text
EnableLogFileValidation = true
```

This configuration has not yet been deployed.

### 7.3 Validation Procedure

After CloudTrail deployment and log delivery, use the AWS CLI validation operation:

```powershell
aws cloudtrail validate-logs `
    --trail-arn "<CLOUDTRAIL-TRAIL-ARN>" `
    --start-time "<START-TIME>" `
    --end-time "<END-TIME>" `
    --region ap-southeast-1
```

Replace the placeholders with the actual trail ARN and investigation period.

Review the validation results for:

- Valid digest files.
- Valid log files.
- Missing log files.
- Modified log files.
- Invalid digest signatures.

A successful validation provides evidence for the specified period. It does not prove that every AWS event was captured or that the original log source was complete.

---

## 8. Log Storage Structure

The centralized archive is intended to use AWS service delivery prefixes.

Examples of expected S3 object prefixes include:

### CloudTrail Account Logs

```text
AWSLogs/366554472163/CloudTrail/
```

### CloudTrail Organization Logs

```text
AWSLogs/o-vdb7sab3n4/
```

### AWS Config Logs

```text
AWSLogs/366554472163/Config/
```

### VPC Flow Logs

The exact Flow Logs object prefix depends on the configured delivery format and destination structure.

These paths describe the intended archive layout. They are not confirmation that objects have been delivered.

---

## 9. Retention and Lifecycle Strategy

The current archive design uses a 30-day default Object Lock retention period in GOVERNANCE mode.

S3 lifecycle management must be designed around the retention policy.

### Retention Considerations

- Lifecycle expiration must not be treated as a method to bypass Object Lock.
- Protected object versions cannot be permanently deleted before their retention expires.
- Noncurrent object versions require separate lifecycle consideration.
- Lifecycle policies must not undermine the required investigation and audit retention period.
- Retention requirements should be reviewed before enabling expiration rules.

No archive lifecycle expiration rule has been implemented in the current Terraform configuration.

The existing source-account Flow Logs bucket has its own 90-day lifecycle rule. That existing configuration is separate and must remain unchanged during Project 05 preparation.

---

## 10. Access Control and Evidence Preservation

The archive reader role is intended to retrieve approved logs without having archive administration permissions.

The archive deployment role is intended to manage approved infrastructure resources.

These responsibilities are separated to reduce the risk of an investigator unintentionally modifying archived evidence.

### Reader Restrictions

The archive reader must not be able to:

- Delete archived objects.
- Change Object Lock retention.
- Modify bucket policies.
- Modify bucket encryption.
- Modify KMS key policies.
- Disable key rotation.
- Schedule key deletion.

### Administrative Restrictions

Archive administration should be limited to the dedicated deployment role and authorized archive account administrators.

Sensitive administrative actions should be monitored and reviewed.

---

## 11. Integrity and Retention Validation Plan

After deployment, perform the following tests.

### S3 Versioning

Verify the bucket versioning status:

```powershell
aws s3api get-bucket-versioning `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

### Object Lock Configuration

Verify Object Lock:

```powershell
aws s3api get-object-lock-configuration `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

### Object Retention

After a test object has been delivered, inspect its retention:

```powershell
aws s3api get-object-retention `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --key "<OBJECT-KEY>" `
    --region ap-southeast-1
```

### Default Encryption

Verify bucket encryption:

```powershell
aws s3api get-bucket-encryption `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

### CloudTrail Integrity

Validate the relevant CloudTrail log period:

```powershell
aws cloudtrail validate-logs `
    --trail-arn "<CLOUDTRAIL-TRAIL-ARN>" `
    --start-time "<START-TIME>" `
    --end-time "<END-TIME>" `
    --region ap-southeast-1
```

### Unauthorized Deletion Test

Using a restricted test identity, attempt an unauthorized deletion of a protected test object version.

Expected result:

- The operation is denied by IAM or the applicable S3 retention control.

Do not use production evidence objects for destructive testing.

### Governance Bypass Test

If a bypass test is required, use a dedicated disposable test object and an explicitly authorized test principal.

Do not grant routine deployment or reader roles unnecessary governance bypass permissions.

Record the test result and preserve the associated audit evidence.

---

## 12. Operational Limitations

The following limitations must be considered:

1. Object Lock retention does not guarantee that the source generated every expected event.
2. Versioning alone does not prevent permanent deletion.
3. GOVERNANCE mode allows authorized bypass.
4. KMS key loss can make archived data inaccessible.
5. CloudTrail digest validation does not replace independent source monitoring.
6. Incorrect bucket policies can prevent legitimate log delivery.
7. Lifecycle rules must be reviewed against retention requirements.
8. Archive access must remain restricted even when logs are retained.

A complete integrity strategy requires both preventive and detective controls.

---

## 13. Completion Criteria

Log integrity and retention controls will be considered validated after:

- Archive bucket Object Lock is enabled.
- Versioning is enabled.
- Default retention is verified.
- SSE-KMS encryption is verified.
- KMS key rotation is verified.
- CloudTrail log file validation is enabled.
- CloudTrail digest validation succeeds for a test period.
- Unauthorized deletion attempts are denied.
- Reader access is confirmed to be read-only.
- Retention behavior is documented.
- CLI evidence and screenshots are collected.