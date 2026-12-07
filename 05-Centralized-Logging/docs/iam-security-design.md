# Project 05 — IAM Security Design

## 1. Purpose

This document describes the Identity and Access Management (IAM) architecture designed for Project 05 — Secure Logging and Centralized Visibility.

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

**Implementation status:** IAM policy and trust relationship templates have been prepared locally and validated for JSON syntax. AWS deployment and live permission testing remain deferred pending target-account activation.

---

## 2. Account and IAM Architecture

| Account | Account ID | IAM responsibility |
|---|---|---|
| Source / Management | `366554472163` | Deployment initiation, security reader initiation, Config recorder role |
| Target / Log Archive | `666102402326` | Archive administration and restricted archive reading |

AWS Region: `ap-southeast-1`

The architecture separates source-side role assumption from archive-side permissions.

The source account does not receive unrestricted administrative access to the archive account.

Instead, dedicated cross-account roles are used for specific Project 05 responsibilities.

---

## 3. IAM Role Inventory

### 3.1 Source Account Roles

| Role | Responsibility |
|---|---|
| `Project05-DeploymentOperatorRole` | Initiates approved deployment operations |
| `Project05-SecurityReaderRole` | Initiates approved archive reading |
| `Project05-ConfigRecorderRole` | Provides AWS Config recorder permissions |

### 3.2 Archive Account Roles

| Role | Responsibility |
|---|---|
| `Project05-CentralizedLoggingRole` | Manages approved archive resources |
| `Project05-LogArchiveReadRole` | Reads approved centralized security logs |

Each role has a separate trust policy and permission policy.

---

## 4. Cross-Account Trust Architecture

### 4.1 Deployment Trust Relationship

The intended deployment role chain is:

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

`arn:aws:iam::366554472163:role/Project05-DeploymentOperatorRole`

The trust policy also requires the dedicated Project 05 deployment ExternalId.

This restricts role assumption to the intended source principal and trust condition.

### 4.2 Reader Trust Relationship

The intended reader role chain is:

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

`arn:aws:iam::366554472163:role/Project05-SecurityReaderRole`

A separate reader ExternalId is required.

The reader ExternalId must not be the same as the deployment ExternalId.

### 4.3 Config Recorder Trust Relationship

The source-side Config recorder role is designed to trust:

`config.amazonaws.com`

The trust policy includes source account and AWS Config source ARN conditions.

This prevents unrelated AWS accounts or service contexts from assuming the role.

---

## 5. ExternalId Security

ExternalId is used as an additional condition in the cross-account role trust policies.

Project 05 uses two distinct ExternalId values:

| Role | ExternalId purpose |
|---|---|
| `Project05-CentralizedLoggingRole` | Deployment role assumption |
| `Project05-LogArchiveReadRole` | Reader role assumption |

The actual ExternalId values are generated during deployment preparation.

Security requirements:

- Do not reuse the Project 01 ExternalId.
- Use separate values for deployment and reader roles.
- Do not commit real values to GitHub.
- Do not place real values in shared screenshots.
- Store deployment configuration securely.
- Replace all example placeholders before creating the roles.

ExternalId is not a password or a replacement for IAM authentication. It is an additional trust-policy condition used to reduce unintended cross-account role assumption.

---

## 6. Deployment Operator Permissions

The source deployment operator role is intended to perform approved Project 05 deployment operations.

Its local permission template includes:

### 6.1 Archive Role Assumption

The role can request STS assumption of:

`arn:aws:iam::666102402326:role/Project05-CentralizedLoggingRole`

It is not intended to assume unrelated archive account roles.

### 6.2 Config Recorder Role Management

The deployment operator permissions are scoped to:

`arn:aws:iam::366554472163:role/Project05-ConfigRecorderRole`

The policy template includes the required IAM operations for creating and managing the dedicated Config recorder role and its approved managed policy attachment.

The approved AWS managed policy is:

`arn:aws:iam::aws:policy/service-role/AWS_ConfigRole`

### 6.3 Permission Boundaries

The deployment operator is not intended to receive unrestricted IAM administration.

Its permissions are limited to the specific Project 05 role and approved archive role assumption.

The deployment permissions must be reviewed against the final Terraform resources before deployment.

---

## 7. Archive Deployment Role Permissions

The archive deployment role is designed to manage the Project 05 archive infrastructure.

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

The planned archive bucket is:

`centralized-security-log-archive-366554472163-666102402326`

The routine bucket management permissions are scoped to this specific bucket ARN wherever the relevant IAM actions support resource-level permissions.

### 7.2 KMS Resource Scope

The KMS policy template scopes management operations to the Project 05 archive account and region.

The KMS key creation operation currently requires resource-level wildcard scope because the key ARN does not exist before creation.

This permission should be reviewed and hardened using supported request-tag or other applicable IAM conditions before production deployment.

### 7.3 Destructive Operations

The current archive permission template does not grant routine S3 bucket deletion or KMS key deletion scheduling.

Terraform also uses lifecycle protection for the archive bucket and KMS key.

These controls reduce the risk of accidental destruction of centralized security evidence.

---

## 8. Archive Reader Permissions

The archive reader role is designed for security investigation and log retrieval.

It is not intended to administer the archive.

Its permissions include:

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

---

## 9. AWS Config Recorder Role

The source account Terraform configuration defines:

`Project05-ConfigRecorderRole`

The role is intended to support AWS Config resource recording and delivery.

Its configuration includes:

- AWS Config service trust policy.
- AWS managed policy `AWS_ConfigRole`.
- A narrowly scoped S3 ListBucket permission for the archive bucket check.

The archive bucket policy is also designed to permit the designated recorder role to perform the required bucket listing operation.

The actual AWS Config recorder and delivery channel have not yet been implemented in the current Terraform configuration.

---

## 10. IAM Policy File Inventory

The following policy and trust templates are prepared locally.

| File | Purpose |
|---|---|
| `archive-role-permissions.json` | Archive deployment role permissions |
| `centralized-logging-trust.json` | Archive deployment role trust |
| `config-recorder-s3-permissions.json` | Config recorder S3 permission reference |
| `config-recorder-trust.json` | Config service trust |
| `deployment-operator-permissions.json` | Source deployment operator permissions |
| `deployment-operator-trust.json` | Source deployment role trust |
| `log-archive-reader-permissions.json` | Archive reader permissions |
| `log-archive-reader-trust.json` | Archive reader role trust |
| `security-reader-permissions.json` | Source security reader permissions |
| `security-reader-trust.json` | Source security reader trust |
| `user-assume-project05-roles.json` | Authorized IAM user role assumption permissions |

The files are templates and have not been attached to live IAM roles.

The Config recorder S3 permission reference is retained for policy documentation. The Terraform configuration also defines the corresponding inline permission, so the reference policy should not be attached redundantly.

---

## 11. IAM Validation Strategy

After target-account activation, perform the following tests.

### 11.1 Identity Verification

Verify the active identity:

```powershell
aws sts get-caller-identity
```

Confirm the expected AWS account and assumed role ARN.

### 11.2 Deployment Role Assumption

Test that the authorized IAM user can assume the source deployment role.

Then verify that the source deployment role can assume the archive deployment role using the correct ExternalId.

### 11.3 Reader Role Assumption

Test that the authorized IAM user can assume the source security reader role.

Verify that it can assume the archive reader role using the separate reader ExternalId.

### 11.4 Negative Trust Tests

Test that:

- An unauthorized principal cannot assume the deployment role.
- An unauthorized principal cannot assume the reader role.
- Incorrect ExternalId values are rejected.
- The deployment role cannot assume unrelated roles.
- The reader role cannot perform archive administration.

### 11.5 Policy Review

Use IAM Access Analyzer and policy simulation where applicable to review permissions.

A successful JSON parse does not prove that a policy grants the intended permissions or that AWS accepts every service integration.

All policies must be reviewed and tested after deployment.

---

## 12. Credential Management

The project uses temporary role credentials for deployment and archive access.

Security requirements:

- Do not hardcode AWS access keys in Terraform files.
- Do not store temporary credentials in Git.
- Do not commit real `terraform.tfvars` files containing sensitive configuration.
- Do not expose session tokens in screenshots or CLI evidence.
- Do not reuse credentials from other IAM users.
- Use the authorized IAM identity and dedicated Project 05 roles.

The repository should contain only sanitized policy templates and example configuration.

---

## 13. IAM Security Limitations and Review Items

The following items require final review before production deployment:

1. Verify the supported IAM resource scope for every action.
2. Review KMS key creation permissions and supported request-tag conditions.
3. Confirm that all archive role permissions match the final Terraform resources.
4. Confirm the exact ExternalId values and trust conditions.
5. Verify the Config service trust and delivery behavior.
6. Verify S3 and KMS service principal permissions.
7. Confirm that the archive reader cannot modify or delete retained evidence.
8. Validate the role assumption chain with real temporary credentials.

IAM policy syntax validation alone is insufficient to establish effective access control.

---

## 14. Completion Criteria

The IAM architecture will be considered validated only after:

- All five dedicated roles are deployed.
- Trust relationships are verified.
- ExternalId conditions are tested.
- Deployment role assumption succeeds.
- Reader role assumption succeeds.
- Unauthorized role assumption is denied.
- Archive reader permissions are verified as read-only.
- KMS decrypt restrictions are validated.
- IAM policy review is completed.
- CLI evidence is collected.