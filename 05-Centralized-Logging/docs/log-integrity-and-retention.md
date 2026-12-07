# Project 05 — Log Integrity and Retention

## 1. Purpose

This document describes the log integrity, retention, and evidence preservation architecture for Project 05 — Secure Logging and Centralized Visibility.

The objective is to protect centralized security logs from unauthorized modification and deletion while maintaining reliable evidence for security investigations, auditing, and incident response.

The architecture combines multiple AWS security controls:

- Amazon S3 Versioning.
- Amazon S3 Object Lock.
- AWS KMS encryption.
- Restricted S3 bucket policies.
- CloudTrail log file integrity validation.
- Least-privilege IAM permissions.
- Controlled log retention.

No single control provides complete protection. The architecture combines storage, identity, encryption, retention, and integrity mechanisms.

## 2. Log Integrity Objectives

Centralized security logs provide important evidence of AWS activity, network communications, and resource configuration changes.

The integrity strategy provides the following protections:

1. Prevent unauthorized modification of archived log objects.
2. Reduce the risk of premature deletion.
3. Preserve previous object versions.
4. Encrypt archived log data.
5. Support verification of CloudTrail log file integrity.
6. Restrict archive administration.
7. Preserve logs for security investigations.
8. Maintain a controlled retention policy.

These controls support evidence preservation and improve the reliability of security investigations and audit activities.

## 3. S3 Versioning

Amazon S3 Versioning is enabled on the centralized archive bucket.

Versioning preserves multiple versions of an object when an object with the same key is uploaded again.

### 3.1 Security Benefits

- Preserves previous object versions.
- Provides recovery options for overwritten objects.
- Helps identify changes to archived objects.
- Supports additional protection when combined with Object Lock.

### 3.2 Configuration

| Setting | Value |
|---|---|
| Service | Amazon S3 |
| Versioning | Enabled |
| Bucket | Project 05 centralized archive |
| Ownership | BucketOwnerEnforced |

### 3.3 Security Limitation

Versioning alone does not prevent deletion.

A sufficiently privileged principal can permanently delete object versions unless additional retention protections apply.

Therefore, Versioning is combined with S3 Object Lock to protect retained object versions.

## 4. S3 Object Lock

S3 Object Lock provides WORM-style protection for archived object versions.

WORM means Write Once, Read Many.

Object Lock helps prevent protected object versions from being deleted or modified during their retention period.

### 4.1 Retention Configuration

| Setting | Value |
|---|---|
| Object Lock | Enabled |
| Default retention | 30 days |
| Retention mode | GOVERNANCE |
| Scope | Archived object versions |

The project uses GOVERNANCE mode for its retention configuration.

### 4.2 GOVERNANCE Mode

GOVERNANCE mode protects retained object versions from ordinary deletion or alteration.

Authorized principals with the required permissions can explicitly bypass governance retention when making an applicable request.

This provides flexibility for controlled administration while maintaining protection against ordinary deletion operations.

Governance bypass permissions should be restricted to designated administrators and excluded from routine reader permissions.

### 4.3 COMPLIANCE Mode

COMPLIANCE mode provides stronger retention protection.

During the retention period, an object version cannot be overwritten or deleted, including by the AWS account root user. Its retention period cannot be shortened or bypassed.

COMPLIANCE mode is more restrictive than GOVERNANCE mode and is appropriate when regulatory or organizational requirements demand stronger immutability.

### 4.4 Important Security Considerations

Object Lock does not protect every aspect of the archive environment.

It does not automatically prevent:

- Modification of unrelated bucket configuration.
- Modification of IAM policies by sufficiently privileged administrators.
- Changes to external monitoring systems.
- Deletion or suspension of the AWS account.
- Unauthorized access through incorrectly configured permissions.

Object Lock must therefore be combined with restricted IAM roles, bucket policies, encryption, and monitoring.

## 5. Default Retention Configuration

The Terraform configuration defines the following retention values:

```hcl
object_lock_retention_days = 30
object_lock_mode           = "GOVERNANCE"
```

The S3 Object Lock configuration applies the default retention period to newly uploaded objects.

The retention period begins when the object version is created.

The default retention setting does not retroactively establish retention for every object version that existed before the configuration was applied.

Existing object versions must be reviewed separately if the archive is populated before retention configuration is finalized.

## 6. AWS KMS Encryption

The archive uses server-side encryption with AWS KMS.

The encryption architecture incorporates:

- Customer-managed KMS key.
- Dedicated Project 05 key alias.
- Automatic key rotation.
- S3 default SSE-KMS encryption.
- S3 Bucket Keys.

### 6.1 Security Benefits

- Protects log data at rest.
- Provides centralized key administration.
- Restricts decryption through IAM and KMS key policies.
- Allows approved security readers to decrypt authorized archive objects.
- Supports auditing of key usage through AWS logging services.

### 6.2 Key Protection

The KMS key is protected through:

- Restricted key policy.
- Limited key administration.
- Dedicated archive reader permissions.
- Controlled key deletion scheduling.
- Automatic key rotation.

The source AWS Config staging bucket uses a separate customer-managed KMS key.

The source and archive keys maintain separate encryption and administration boundaries. The S3 replication role receives the required source-key decryption and destination-key encryption permissions.

The archive KMS key must not be deleted while archived objects depend on it.

Disabling or deleting the key can make encrypted log data inaccessible.

## 7. CloudTrail Log File Integrity Validation

AWS CloudTrail supports log file integrity validation using digest files.

CloudTrail digest files contain information that allows verification of delivered log files.

The validation process uses cryptographic hashing and digital signatures to help detect whether log files have been modified or deleted after delivery.

### 7.1 Purpose

CloudTrail log file integrity validation helps establish confidence in the authenticity and integrity of delivered CloudTrail log files.

It supports:

- Security investigations.
- Audit evidence.
- Detection of unexpected modification.
- Detection of missing log files.
- Forensic review.

### 7.2 Trail Configuration

The CloudTrail trail enables log file validation through the following configuration:

```text
EnableLogFileValidation = true
```

### 7.3 Validation Procedure

Use the AWS CLI validation operation to inspect a selected CloudTrail log period:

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

A successful validation provides integrity evidence for the specified period. It does not prove that every expected AWS event was generated or captured.

## 8. Log Storage Structure

The centralized archive uses AWS service delivery prefixes.

Examples of the archive object prefixes include:

### 8.1 CloudTrail Account Logs

```text
AWSLogs/<SOURCE_ACCOUNT_ID>/CloudTrail/
```

### 8.2 CloudTrail Organization Logs

```text
AWSLogs/<ORGANIZATION_ID>/
```

### 8.3 AWS Config Logs

```text
AWSLogs/<SOURCE_ACCOUNT_ID>/Config/
```

### 8.4 VPC Flow Logs

The exact VPC Flow Logs object prefix depends on the configured delivery format and destination structure.

These prefixes provide a logical organization of archived security records and support resource-specific investigation.

## 9. Retention and Lifecycle Strategy

The archive uses a 30-day default Object Lock retention period in GOVERNANCE mode.

S3 lifecycle management must be designed around the retention policy.

### 9.1 Retention Considerations

- Lifecycle expiration must not be treated as a method to bypass Object Lock.
- Protected object versions cannot be permanently deleted before their retention expires.
- Noncurrent object versions require separate lifecycle consideration.
- Lifecycle policies must not undermine the required investigation and audit retention period.
- Retention requirements must be reviewed before enabling expiration rules.

No automatic archive lifecycle expiration rule is defined in the current Terraform configuration.

The existing source-account Flow Logs bucket has a separate 90-day lifecycle rule. That configuration is independent of the centralized archive retention policy and remains unchanged.

## 10. Access Control and Evidence Preservation

The archive reader role retrieves approved logs without archive administration permissions.

The archive deployment role manages approved infrastructure resources.

These responsibilities are separated to reduce the risk of an investigator unintentionally modifying archived evidence.

### 10.1 Reader Restrictions

The archive reader role is restricted from:

- Deleting archived objects.
- Changing Object Lock retention.
- Modifying bucket policies.
- Modifying bucket encryption.
- Modifying KMS key policies.
- Disabling key rotation.
- Scheduling KMS key deletion.

Reader permissions are limited to the required archive prefixes and read operations.

### 10.2 Administrative Restrictions

Archive administration is limited to the dedicated deployment role and authorized archive account administrators.

Sensitive administrative actions are subject to monitoring and review.

Governance bypass permissions are not included in routine archive reader permissions.

## 11. Integrity and Retention Validation Procedures

The following AWS CLI procedures provide a consistent method for inspecting archive integrity and retention controls.

### 11.1 S3 Versioning

Verify the bucket versioning status:

```powershell
aws s3api get-bucket-versioning `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Expected configuration:

- Versioning status is `Enabled`.

### 11.2 Object Lock Configuration

Verify Object Lock:

```powershell
aws s3api get-object-lock-configuration `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Expected configuration:

- Object Lock is enabled.
- Default retention is 30 days.
- Retention mode is `GOVERNANCE`.

### 11.3 Object Retention

After an object has been delivered, inspect its retention:

```powershell
aws s3api get-object-retention `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --key "<OBJECT-KEY>" `
    --region ap-southeast-1
```

Verify the retention mode and retain-until date.

### 11.4 Default Encryption

Verify bucket encryption:

```powershell
aws s3api get-bucket-encryption `
    --bucket "<ARCHIVE-BUCKET-NAME>" `
    --region ap-southeast-1
```

Verify that the default encryption configuration uses the designated archive KMS key and SSE-KMS.

### 11.5 CloudTrail Integrity

Validate the relevant CloudTrail log period:

```powershell
aws cloudtrail validate-logs `
    --trail-arn "<CLOUDTRAIL-TRAIL-ARN>" `
    --start-time "<START-TIME>" `
    --end-time "<END-TIME>" `
    --region ap-southeast-1
```

Review the validation output for missing or modified log files and invalid digest signatures.

### 11.6 Unauthorized Deletion Test

Use a restricted test identity to attempt deletion of a protected test object version.

Expected result:

- The operation is denied by IAM or the applicable S3 retention control.

Do not use protected production evidence objects for destructive testing.

### 11.7 GOVERNANCE Bypass Test

If a bypass test is required, use a dedicated disposable test object and an explicitly authorized test principal.

Do not grant routine deployment or reader roles unnecessary governance bypass permissions.

Record the test result and preserve the associated audit evidence.

## 12. Operational Limitations

The following limitations are considered in the integrity and retention design:

1. Object Lock retention does not guarantee that the source generated every expected event.
2. Versioning alone does not prevent permanent deletion.
3. GOVERNANCE mode allows authorized bypass.
4. KMS key loss can make archived data inaccessible.
5. CloudTrail digest validation does not replace independent source monitoring.
6. Incorrect bucket policies can prevent legitimate log delivery.
7. Lifecycle rules must be reviewed against retention requirements.
8. Archive access must remain restricted even when logs are retained.
9. Replication failures can affect the availability of centralized Config records.
10. Object Lock retention and KMS encryption provide different protections and must be managed independently.

A complete integrity strategy requires both preventive and detective controls.

## 13. Security Outcomes

| Security area | Outcome |
|---|---|
| S3 Versioning | Preserves previous object versions |
| Object Lock | Protects retained object versions against ordinary deletion |
| GOVERNANCE retention | Provides configurable retention with controlled bypass |
| KMS encryption | Protects archived log data at rest |
| Key administration | Restricts sensitive encryption operations |
| CloudTrail integrity validation | Helps detect missing or modified delivered log files |
| IAM separation | Separates archive reading from administration |
| Bucket policies | Restricts access and enforces secure transport |
| Lifecycle controls | Keeps object expiration behavior aligned with retention requirements |
| Replication | Supports cross-account preservation of AWS Config records |

## 14. Conclusion

Project 05 uses layered integrity and retention controls to protect centralized AWS security logs.

Amazon S3 Versioning preserves object versions, while Object Lock provides retention protection. AWS KMS encrypts staging and archive data using separate customer-managed keys.

CloudTrail log file integrity validation supports verification of delivered audit records. Dedicated IAM roles and restricted bucket policies separate archive administration from security investigation access.

Together, these controls strengthen evidence preservation, support forensic investigations, and improve the reliability of centralized security logging.