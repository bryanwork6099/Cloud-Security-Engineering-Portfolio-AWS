# Project 05 — Secure Logging and Centralized Visibility

## 1. Project Overview

This project establishes a centralized AWS security logging architecture using a dedicated log archive account and a separate source/management account.

The objective is to provide a protected, auditable location for centralized security logs while applying least-privilege access, encryption, retention controls, and cross-account separation.

The architecture separates log generation, initial delivery, archival storage, and security-reader access. Existing source-account logging configurations are preserved to maintain continuity and prevent disruption to existing workloads.

## 2. Account Architecture

| Account | Account ID | Responsibility |
|---|---|---|
| Source / Management | `<SOURCE_ACCOUNT_ID>` | Generates security logs, operates source-side delivery resources, and manages deployment |
| Target / Log Archive | `<ARCHIVE_ACCOUNT_ID>` | Stores and protects centralized security logs |

**AWS Region:** `ap-southeast-1`

**AWS Organizations ID:** `<ORGANIZATION_ID>`

The architecture uses a separate archive account as a security boundary. This separation reduces the risk of log tampering or unauthorized deletion through compromised source-account credentials.

## 3. Architecture Design

The centralized logging architecture incorporates:

- AWS Organizations integration.
- Organization-level AWS CloudTrail logging.
- AWS Config resource recording.
- A source-account AWS Config staging bucket.
- Same-region, cross-account S3 replication of AWS Config objects to the archive account.
- VPC Flow Logs integration with centralized archival storage.
- A dedicated Amazon S3 log archive.
- Separate source-staging and archive KMS encryption keys.
- S3 Versioning and Object Lock on the archive bucket.
- Dedicated cross-account deployment, replication, and reader roles.
- CloudWatch monitoring and alarms.
- Log delivery, integrity, access, and retention controls.

### 3.1 Log Delivery Architecture

| Log source | Initial delivery | Central archive path |
|---|---|---|
| AWS CloudTrail | CloudTrail service delivery | Direct delivery to the archive S3 bucket |
| AWS Config | Source-account S3 staging bucket | Same-region, cross-account S3 replication to the archive bucket |
| VPC Flow Logs | Existing S3 and CloudWatch Logs destinations | Centralized archive integration while preserving existing destinations |

#### AWS CloudTrail

AWS CloudTrail provides account and organization activity records. The architecture uses direct delivery to the centralized archive bucket, with restricted bucket permissions and KMS encryption protecting stored log objects.

#### AWS Config

AWS Config records supported resource configurations and delivers configuration history and snapshot files to a dedicated source-account staging bucket.

The staging bucket uses a separate customer-managed KMS key. Amazon S3 replicates eligible Config objects to the archive account using a dedicated replication role.

The destination archive bucket encrypts replicated objects using its own customer-managed KMS key.

The staging bucket does not use Object Lock. Object Lock is applied to the destination archive bucket.

#### VPC Flow Logs

VPC Flow Logs provide network traffic metadata for security monitoring and investigation.

Existing S3 and CloudWatch Logs destinations are preserved. Centralized archival delivery is integrated without requiring the removal or replacement of existing destinations.

#### Replication Scope

AWS Config replication uses same-region, cross-account S3 replication.

Cross-region replication is not enabled. The architecture therefore distinguishes account separation from geographic replication.

## 4. Security Controls

### 4.1 Identity and Access Management

Dedicated Project 05 IAM roles provide separation of deployment, archive administration, log reading, configuration recording, and replication responsibilities.

| Role | Account | Purpose |
|---|---|---|
| `Project05-DeploymentOperatorRole` | Source | Performs authorized Project 05 deployment operations |
| `Project05-CentralizedLoggingRole` | Archive | Provides the trusted cross-account deployment role in the archive account |
| `Project05-SecurityReaderRole` | Source | Provides the authorized source-side reader identity |
| `Project05-LogArchiveReadRole` | Archive | Provides restricted archive log-reading access |
| `Project05-ConfigRecorderRole` | Source | Allows AWS Config to record supported resources and deliver configuration data |
| `Project05-S3ReplicationRole` | Source | Allows Amazon S3 to replicate eligible Config objects to the archive bucket |

Cross-account trust policies use specific principals and separate ExternalId values where applicable. Deployment and reader trust relationships use distinct ExternalId values.

The S3 replication role is trusted by the Amazon S3 service and is restricted to the required source and destination resources.

These role boundaries support least-privilege access and reduce unnecessary permission sharing between deployment, logging, and investigation activities.

### 4.2 Log Archive Protection

The archive bucket incorporates the following security controls:

- S3 Block Public Access.
- Bucket-owner-enforced object ownership.
- S3 Versioning.
- S3 Object Lock.
- 30-day default retention in GOVERNANCE mode.
- SSE-KMS encryption.
- Restricted bucket policies.
- TLS-only access.
- Terraform destruction protection.

GOVERNANCE mode provides retention protection while allowing authorized principals with the required permissions to bypass retention. It is not equivalent to COMPLIANCE mode.

The source AWS Config staging bucket is separately protected with public-access blocking, enforced object ownership, Versioning, and SSE-KMS encryption. It does not have Object Lock enabled.

The archive configuration does not define an automatic archive lifecycle expiration rule. Retention and deletion requirements are therefore governed by the archive retention controls and the applicable operational procedures.

### 4.3 Encryption and Key Management

Separate customer-managed AWS KMS keys protect:

- Source-account AWS Config staging data.
- Target-account centralized archive data.

Key rotation is enabled in the Terraform configuration.

The replication design uses the source KMS key for decryption and the destination KMS key for encryption. The replication role receives the permissions required for these operations.

Archive reader permissions are separately restricted so that log-reading access does not automatically grant key administration or archive-management privileges.

KMS policies scope usage to relevant services, roles, and encryption contexts wherever supported.

### 4.4 Least-Privilege Access

IAM permissions are scoped to Project 05 roles, resources, and required service actions wherever practical.

The architecture restricts:

- Archive bucket access to approved principals and service delivery paths.
- Reader access to intended account and organization log prefixes.
- Replication permissions to the required AWS Config object paths.
- KMS usage to authorized services and roles.
- Deployment permissions to the resources and operations required by Project 05.

Administrative, deployment, replication, and reader responsibilities remain separated.

## 5. Terraform Infrastructure

Terraform provides infrastructure-as-code definitions for the centralized logging architecture.

The configuration covers:

- AWS provider configuration for the source and archive accounts.
- Cross-account archive provider assumption.
- Project variables and outputs.
- Source-account AWS Config staging bucket.
- Source staging KMS key.
- Archive S3 bucket and Object Lock configuration.
- Archive bucket policy.
- Archive KMS key and key policy.
- AWS Config recorder IAM role.
- S3 replication IAM role and replication configuration.

The archive bucket includes Terraform lifecycle protection to reduce accidental destruction. Object Lock provides an additional layer of protection for retained objects.

The archive bucket name and other deployment-specific values are supplied through Terraform variables rather than embedded as credentials or secrets in source files.

ExternalId values are supplied securely and are not committed to the Git repository.

## 6. Existing Source-Account Resources

The architecture preserves existing VPC Flow Logs configurations in the source account.

The identified Flow Logs are:

| Flow Log ID | Existing destination |
|---|---|
| `<EXISTING_FLOW_LOG_S3>` | Existing S3 destination |
| `<EXISTING_FLOW_LOG_CLOUDWATCH>` | Existing CloudWatch Logs destination |

The existing CloudWatch Logs group is:

`/aws/vpc/cloud-security-portfolio-dev/flow-logs`

Existing destinations are retained to maintain logging continuity and avoid unnecessary infrastructure changes.

The architecture does not reuse existing S3 buckets or Terraform state resources as the new centralized archive.

The existing Project 01 cross-account role remains separate from the Project 05 IAM design.

## 7. Monitoring and Operational Visibility

CloudWatch provides operational visibility for the centralized logging environment.

Monitoring coverage includes:

- Log delivery health.
- AWS Config recording and delivery.
- S3 replication failures.
- Archive access activity.
- Relevant KMS and S3 operational events.
- Security-related service errors.

CloudWatch metrics, alarms, and log analysis support operational troubleshooting and security investigation.

Monitoring complements the underlying storage protections by helping identify delivery interruptions, unexpected access patterns, and configuration issues.

## 8. Deployment and Operational Security

The architecture incorporates the following safeguards:

- Separate source and archive AWS accounts.
- Dedicated cross-account IAM roles.
- Restricted trust relationships and ExternalId conditions.
- No reuse of another IAM user's access keys.
- No modification of unrelated cross-account roles.
- Preservation of existing VPC Flow Logs destinations.
- Separate KMS keys for staging and archive data.
- No real ExternalId values or credentials committed to Git.
- S3 public-access blocking and TLS-only bucket access.
- Object Lock retention and Terraform destruction protection.
- Scoped S3 replication and KMS permissions.
- Separation of deployment, administration, replication, and reader access.

These safeguards reduce the risk of unauthorized access, accidental deletion, log tampering, and disruption to existing logging infrastructure.

## 9. Security Outcomes

The centralized logging architecture provides several security benefits:

| Security area | Outcome |
|---|---|
| Account separation | Centralized logs are isolated from the source account |
| Identity security | Dedicated IAM roles separate deployment, replication, and reader access |
| Data protection | Customer-managed KMS keys encrypt staging and archive data |
| Retention protection | S3 Versioning and Object Lock protect archived objects |
| Network visibility | VPC Flow Logs provide network traffic metadata |
| Configuration visibility | AWS Config records supported resource configurations |
| Activity auditing | AWS CloudTrail provides account and organization activity records |
| Operational monitoring | CloudWatch supports log delivery and service monitoring |
| Infrastructure safety | Terraform lifecycle protection reduces accidental resource destruction |

## 10. Project Deliverables

The project documentation and infrastructure definitions cover:

- Centralized logging architecture.
- Cross-account IAM trust and permission policies.
- Terraform infrastructure configuration.
- Source-account AWS Config staging.
- Cross-account S3 replication.
- Central archive storage and retention controls.
- KMS encryption and key policies.
- Deployment and validation procedures.
- Cost and security considerations.
- Log integrity and retention design.
- Monitoring and alerting design.
- CLI evidence and screenshot documentation.