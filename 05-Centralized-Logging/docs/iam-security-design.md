# Project 05 — IAM Security Design

## 1. Purpose

This document describes the Identity and Access Management (IAM) architecture for Project 05 — Secure Logging and Centralized Visibility.

The objective is to establish secure, controlled access between the source AWS account and the centralized log archive account.

The IAM design follows these principles:

- Least privilege.
- Cross-account role assumption.
- Explicit trust relationships.
- Separation of administrative and read-only responsibilities.
- ExternalId-based cross-account trust conditions.
- Dedicated service roles.
- Restricted resource access.
- Temporary credentials instead of long-term access keys.

The architecture separates deployment operations, security investigation, AWS Config recording, and S3 replication into dedicated IAM roles.

## 2. Account and IAM Architecture

| Account | Account ID | IAM responsibility |
|---|---|---|
| Source / Management | `<SOURCE_ACCOUNT_ID>` | Deployment initiation, security reader initiation, Config recording, and S3 replication |
| Target / Log Archive | `<ARCHIVE_ACCOUNT_ID>` | Archive administration and restricted archive reading |

AWS Region: `ap-southeast-1`

The architecture separates source-side role assumption from archive-side permissions.

The source account does not receive unrestricted administrative access to the archive account.

Instead, dedicated cross-account roles are used for specific Project 05 responsibilities.

## 3. IAM Role Inventory

### 3.1 Source Account Roles

| Role | Responsibility |
|---|---|
| `Project05-DeploymentOperatorRole` | Initiates approved deployment operations |
| `Project05-SecurityReaderRole` | Initiates approved archive reading |
| `Project05-ConfigRecorderRole` | Provides AWS Config recorder permissions |
| `Project05-S3ReplicationRole` | Performs authorized cross-account S3 replication |

### 3.2 Archive Account Roles

| Role | Responsibility |
|---|---|
| `Project05-CentralizedLoggingRole` | Manages approved archive resources |
| `Project05-LogArchiveReadRole` | Reads approved centralized security logs |

Each role has a dedicated trust relationship and permission boundary appropriate to its function.

## 4. Cross-Account Trust Architecture

### 4.1 Deployment Trust Relationship

The deployment role chain is:

```text
Authorized IAM User
        |
        v
Project05-DeploymentOperatorRole
        |
        v
Project05-CentralizedLoggingRole
        |
        v
Centralized S3 Archive and KMS
```

The archive deployment role trusts the exact source deployment role:

```text
arn:aws:iam::<SOURCE_ACCOUNT_ID>:role/Project05-DeploymentOperatorRole
```

The trust policy also requires the dedicated Project 05 deployment ExternalId.

This restricts role assumption to the intended source principal and trust condition.

### 4.2 Reader Trust Relationship

The reader role chain is:

```text
Authorized IAM User
        |
        v
Project05-SecurityReaderRole
        |
        v
Project05-LogArchiveReadRole
        |
        v
Approved Archive Log Objects
```

The archive reader role trusts:

```text
arn:aws:iam::<SOURCE_ACCOUNT_ID>:role/Project05-SecurityReaderRole
```

A separate reader ExternalId is required.

The reader ExternalId must not be the same as the deployment ExternalId.

### 4.3 Config Recorder Trust Relationship

The source-side Config recorder role trusts:

```text
config.amazonaws.com
```

The trust policy includes source account and AWS Config source ARN conditions.

This restricts role assumption to the intended AWS Config service context.

### 4.4 S3 Replication Trust Relationship

The S3 replication role trusts:

```text
s3.amazonaws.com
```

The role provides the permissions required for AWS S3 to replicate approved AWS Config objects from the source staging bucket to the centralized archive bucket.

Its permissions are scoped to the source bucket, destination bucket, relevant object prefix, and required KMS keys.

## 5. ExternalId Security

ExternalId is used as an additional condition in the cross-account role trust policies.

Project 05 uses two distinct ExternalId values:

| Role | ExternalId purpose |
|---|---|
| `Project05-CentralizedLoggingRole` | Deployment role assumption |
| `Project05-LogArchiveReadRole` | Reader role assumption |

The actual ExternalId values are supplied through secure deployment configuration.

Security requirements:

- Do not reuse the Project 01 ExternalId.
- Use separate values for deployment and reader roles.
- Do not commit real values to GitHub.
- Do not place real values in shared screenshots.
- Store deployment configuration securely.
- Replace example placeholders before creating the roles.

ExternalId is not a password or a replacement for IAM authentication. It is an additional trust-policy condition used to reduce unintended cross-account role assumption.

## 6. Deployment Operator Permissions

The source deployment operator role performs approved Project 05 deployment operations.

Its permission template includes the following access areas.

### 6.1 Archive Role Assumption

The role can request STS assumption of:

```text
arn:aws:iam::<ARCHIVE_ACCOUNT_ID>:role/Project05-CentralizedLoggingRole
```

It is not intended to assume unrelated archive account roles.

### 6.2 Config Recorder Role Management

The deployment operator permissions are scoped to:

```text
arn:aws:iam::<SOURCE_ACCOUNT_ID>:role/Project05-ConfigRecorderRole
```

The policy includes the required IAM operations for creating and managing the dedicated Config recorder role and its approved managed policy attachment.

The approved AWS managed policy is:

```text
arn:aws:iam::aws:policy/service-role/AWS_ConfigRole
```

### 6.3 Permission Boundaries

The deployment operator does not receive unrestricted IAM administration.

Its permissions are limited to the specific Project 05 role and approved archive role assumption.

Deployment permissions are reviewed against the Terraform resources and the intended service integrations.

## 7. Archive Deployment Role Permissions

The archive deployment role manages the Project 05 archive infrastructure.

Its permission template covers:

- S3 archive bucket management.
- S3 bucket policy management.
- S3 Block Public Access configuration.
- S3 ownership controls.
- S3 Versioning.
- S3 Object Lock configuration.
- S3 encryption configuration.
- KMS key creation and management.
- KMS alias management.
- KMS key rotation configuration.
- KMS key policy management.

### 7.1 S3 Resource Scope

The archive bucket is identified as:

```text
<ARCHIVE_BUCKET_NAME>
```

Routine bucket management permissions are scoped to this specific bucket ARN wherever the relevant IAM actions support resource-level permissions.

### 7.2 KMS Resource Scope

The KMS policy template scopes management operations to the Project 05 archive account and region.

The KMS key creation operation requires resource-level wildcard scope because the key ARN does not exist before creation.

Where supported, request-tag and other applicable IAM conditions should be used to constrain key creation.

### 7.3 Destructive Operations

The routine archive permission template does not grant S3 bucket deletion or KMS key deletion scheduling.

Terraform also uses lifecycle protection for the archive bucket and KMS key.

These controls reduce the risk of accidental destruction of centralized security evidence.

## 8. Archive Reader Permissions

The archive reader role supports security investigation and log retrieval.

It does not administer the archive.

### 8.1 S3 List Access

The reader can list approved archive prefixes associated with:

- Source account logs.
- AWS Organizations logs.

The policy uses prefix restrictions to prevent unrestricted bucket listing.

### 8.2 S3 Object Retrieval

The reader can retrieve approved objects and object versions from the archive.

The intended actions include:

- `s3:GetObject`
- `s3:GetObjectVersion`

Object access is scoped to the intended archive prefixes.

### 8.3 KMS Decryption

The reader is granted `kms:Decrypt` for the designated archive key.

The permission is constrained by:

- The exact KMS key.
- S3 as the calling service.
- The archive bucket encryption context.

The reader role does not receive KMS key administration permissions.

### 8.4 Read-Only Boundary

The archive reader must not receive permissions to:

- Delete archive objects.
- Modify archive bucket policies.
- Change Object Lock retention.
- Modify bucket encryption.
- Modify KMS key policies.
- Schedule KMS key deletion.
- Administer archive infrastructure.

## 9. AWS Config Recorder Role

The source account Terraform configuration defines:

```text
Project05-ConfigRecorderRole
```

The role supports AWS Config resource recording and delivery.

Its configuration includes:

- AWS Config service trust policy scoped by source account and source ARN.
- AWS managed policy `AWS_ConfigRole`.
- A narrowly scoped `s3:ListBucket` permission on the source-account Config staging bucket.

The staging bucket policy separately authorizes the AWS Config service to deliver configuration objects.

The recorder role bucket-listing permission is defined in:

```text
terraform/iam-config-recorder.tf
```

This Terraform configuration is the authoritative source for the additional staging bucket permission.

The Terraform configuration also defines the AWS Config recorder and delivery channel.

## 10. S3 Replication Role

The source account Terraform configuration defines:

```text
Project05-S3ReplicationRole
```

The role enables same-region cross-account replication from the Config staging bucket to the centralized archive bucket.

### 10.1 Trust Relationship

The role trusts the Amazon S3 service principal:

```text
s3.amazonaws.com
```

### 10.2 Source Permissions

The role receives the source-side permissions required to:

- Read source bucket versioning and replication configuration.
- Retrieve source object version information.
- Read source object versions and replication metadata.
- Decrypt source objects using the staging KMS key through S3.

### 10.3 Destination Permissions

The role receives destination permissions required to:

- Replicate objects.
- Replicate object tags.
- Encrypt replicated objects using the archive KMS key.

Destination object permissions are restricted to the approved Config archive prefix.

### 10.4 Replication Security Boundaries

The replication configuration uses:

- Same-region cross-account replication.
- SSE-KMS encrypted object replication.
- Dedicated source and destination customer-managed KMS keys.
- A restricted Config object prefix.
- Delete-marker replication disabled.

The role does not receive general archive administration permissions.

## 11. IAM Policy File Inventory

The following policy and trust templates form the Project 05 IAM configuration.

| File | Purpose |
|---|---|
| `archive-role-permissions.json` | Archive deployment role permissions |
| `centralized-logging-trust.json` | Archive deployment role trust |
| `config-recorder-trust.json` | Config service trust |
| `deployment-operator-permissions.json` | Source deployment operator permissions |
| `deployment-operator-trust.json` | Source deployment role trust |
| `log-archive-reader-permissions.json` | Archive reader permissions |
| `log-archive-reader-trust.json` | Archive reader role trust |
| `security-reader-permissions.json` | Source security reader permissions |
| `security-reader-trust.json` | Source security reader trust |
| `user-assume-project05-roles.json` | Authorized IAM user role assumption permissions |

These templates are maintained as JSON policy documents and are validated locally for syntax and encoding.

Terraform also defines service-role permissions and infrastructure relationships in the project configuration.

## 12. IAM Validation Procedures

The following procedures provide a consistent approach to validating IAM identities, trust relationships, and effective permissions.

### 12.1 Identity Verification

Verify the active identity:

```powershell
aws sts get-caller-identity
```

Confirm the expected AWS account and principal ARN.

### 12.2 Deployment Role Assumption

Test that the authorized IAM identity can assume the source deployment role.

Then verify that the source deployment role can assume the archive deployment role using the correct ExternalId.

Example source role assumption:

```powershell
aws sts assume-role `
    --role-arn "arn:aws:iam::<SOURCE_ACCOUNT_ID>:role/Project05-DeploymentOperatorRole" `
    --role-session-name "Project05DeploymentValidation"
```

Use the resulting temporary credentials through a secure session mechanism.

### 12.3 Reader Role Assumption

Test that the authorized IAM identity can assume the source security reader role.

Verify that it can assume the archive reader role using the separate reader ExternalId.

### 12.4 Negative Trust Tests

Verify that:

- An unauthorized principal cannot assume the deployment role.
- An unauthorized principal cannot assume the reader role.
- Incorrect ExternalId values are rejected.
- The deployment role cannot assume unrelated roles.
- The reader role cannot perform archive administration.

### 12.5 Policy Review

Use IAM Access Analyzer and policy simulation where applicable to review permissions.

A successful JSON parse does not prove that a policy grants the intended permissions or that AWS accepts every service integration.

Policy validation should include effective permissions, resource scope, trust conditions, and service-specific requirements.

## 13. Credential Management

The project uses temporary role credentials for deployment and archive access.

Security requirements:

- Do not hardcode AWS access keys in Terraform files.
- Do not store temporary credentials in Git.
- Do not commit real `terraform.tfvars` files containing sensitive configuration.
- Do not expose session tokens in screenshots or CLI evidence.
- Do not reuse credentials from other IAM users.
- Use the authorized IAM identity and dedicated Project 05 roles.
- Store ExternalId values and other sensitive deployment configuration securely.

The repository contains sanitized policy templates and example configuration rather than live credentials.

## 14. IAM Security Considerations

The following controls are important to the security of the IAM architecture:

1. Verify the supported IAM resource scope for every action.
2. Review KMS key creation permissions and supported request-tag conditions.
3. Match archive role permissions to the Terraform resources.
4. Protect ExternalId values and maintain separate deployment and reader values.
5. Verify the Config service trust and delivery permissions.
6. Verify S3 and KMS service principal permissions.
7. Prevent the archive reader from modifying or deleting retained evidence.
8. Use temporary credentials for role assumption.
9. Monitor sensitive IAM, KMS, and S3 administration operations.
10. Review effective permissions periodically.

IAM policy syntax validation alone is insufficient to establish effective access control. Trust relationships and authorization behavior must also be evaluated against the deployed AWS environment.

## 15. Security Outcomes

| Security area | Outcome |
|---|---|
| Least privilege | Role permissions are scoped to defined Project 05 responsibilities |
| Cross-account trust | Dedicated source and archive roles establish explicit trust relationships |
| ExternalId conditions | Deployment and reader role assumptions use separate ExternalId values |
| Administrative separation | Archive deployment and archive reading are separate responsibilities |
| Config service access | Dedicated role provides AWS Config recorder permissions |
| S3 replication | Dedicated role supports restricted cross-account Config replication |
| Archive reader | S3 retrieval and KMS decryption are separated from administration |
| Credential management | Temporary role credentials reduce reliance on long-term access keys |
| Evidence protection | Reader permissions exclude archive administration and destructive operations |

## 16. Conclusion

Project 05 uses dedicated IAM roles to establish controlled access between the source account and centralized archive account.

The architecture separates deployment operations, archive reading, AWS Config recording, and S3 replication. Cross-account trust relationships use specific role principals and separate ExternalId conditions for deployment and reader access.

The archive reader role is restricted to approved log retrieval and KMS decryption, while archive administration is assigned to a dedicated deployment role.

Together, these IAM controls establish clear administrative boundaries, reduce unnecessary privileges, and support the secure preservation and investigation of centralized AWS security logs.