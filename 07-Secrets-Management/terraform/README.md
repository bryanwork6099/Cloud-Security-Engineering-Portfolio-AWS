# Project 07 — Terraform Configuration Reference

## 1. Purpose

This directory documents the Terraform configuration conventions and infrastructure-as-code considerations for the AWS Secrets Management project.

The deployed Project 07 resources are managed through AWS CLI operations. Terraform is not the deployment mechanism for these resources.

This separation prevents Terraform from creating duplicate infrastructure or unintentionally changing resources that are already managed independently.

## 2. Infrastructure Management

The following resources are managed outside Terraform:

| Component | AWS Resource | Management Method |
|---|---|---|
| Secret storage | AWS Secrets Manager | AWS CLI |
| Encryption key | AWS KMS customer-managed key | AWS CLI |
| KMS alias | `alias/project07-secrets-key` | AWS CLI |
| Application identity | `Project07-Secrets-App-Role` | AWS CLI |
| Rotation identity | `Project07-Secrets-Rotation-Role` | AWS CLI |
| Rotation automation | `Project07-Secrets-Rotation` Lambda | AWS CLI |
| Synthetic credential backend | DynamoDB table | AWS CLI |
| Runtime logs | Amazon CloudWatch Logs | AWS CLI |
| Audit events | Existing AWS CloudTrail trail | Existing configuration |

The synthetic DynamoDB backend is used to demonstrate credential rotation without modifying an existing RDS database or its managed secret.

## 3. Directory Contents

| File | Purpose |
|---|---|
| `README.md` | Terraform configuration and management guidance |
| `versions.tf` | Terraform and AWS provider version constraints |
| `variables.tf` | Reusable project configuration variables |
| `secrets.tf` | Reserved for future Terraform configuration |
| `kms.tf.reference` | Preserved KMS configuration reference; not loaded by Terraform |

The `.reference` extension is intentional. Terraform does not automatically load this file as an active configuration file.

The KMS key and alias represented in `kms.tf.reference` already exist as CLI-managed resources. Do not rename this reference file to `.tf` or apply it as a new resource configuration without first designing and validating an explicit Terraform import and state-management process.

## 4. Resource Naming

Project resources use a consistent `Project07` naming convention.

| Resource | Name |
|---|---|
| Secrets Manager secret | `project07/app/database/credentials` |
| KMS alias | `alias/project07-secrets-key` |
| Application IAM role | `Project07-Secrets-App-Role` |
| Rotation IAM role | `Project07-Secrets-Rotation-Role` |
| Rotation Lambda | `Project07-Secrets-Rotation` |
| Synthetic backend | `project07-synthetic-credential-backend` |

## 5. Security Design

### Encryption

The Project 07 secret is encrypted using a dedicated customer-managed AWS KMS key.

IAM permissions restrict access to the designated secret and encryption key. The application role uses the secret ARN as an encryption-context condition for decryption access.

### Identity and Access Management

The application role is limited to retrieving and describing the designated secret and performing the required KMS decryption operation.

The rotation role receives the permissions required for the rotation workflow, synthetic backend access, KMS operations, and CloudWatch logging.

### Secrets Manager

AWS Secrets Manager provides centralized secret storage, versioning, and scheduled rotation.

Secret values must not be embedded in Terraform variables, outputs, source code, logs, or source control.

### Credential Rotation

The rotation Lambda implements the four-stage Secrets Manager rotation workflow:

1. `createSecret`
2. `setSecret`
3. `testSecret`
4. `finishSecret`

The synthetic backend stores a password digest rather than the plaintext password. It is a demonstration backend and does not represent a production database integration.

## 6. Terraform State Security

Terraform state can contain sensitive infrastructure information and, depending on resource attributes, secret material.

Apply the following controls whenever Terraform is used for future infrastructure changes:

- Never commit Terraform state files or state backups.
- Restrict access to state storage.
- Encrypt remote state at rest.
- Use state locking where supported by the selected backend.
- Restrict state access to authorized operators.
- Avoid storing secret values in Terraform variables or outputs.
- Review Terraform plans before applying changes.

The repository `.gitignore` excludes Terraform state files, variable files, and saved plans.

## 7. Configuration Validation

The Terraform version and provider constraints are defined in `versions.tf`.

For future Terraform-managed resources, the following commands can be used to inspect and validate the configuration:

```powershell
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

These commands do not deploy the CLI-managed Project 07 resources. The current directory does not define an active Terraform deployment for those resources.

Do not use `terraform apply` to recreate the existing KMS key, secret, IAM roles, Lambda function, or DynamoDB table.

## 8. Resource Protection

Project 07 resource management must remain isolated from the other portfolio projects.

The following resources must not be modified as part of this project:

- Existing RDS database and its RDS-managed secret.
- Existing CloudTrail configuration.
- IAM roles and resources belonging to Projects 01–06.
- Other existing portfolio infrastructure.

Any future adoption of existing resources into Terraform state requires an explicit import plan, state backup, configuration review, and controlled validation.

## 9. Cost Considerations

Potential costs associated with the deployed architecture include:

- AWS Secrets Manager secret storage and API requests.
- AWS KMS customer-managed key usage.
- AWS Lambda invocations and execution duration.
- Amazon DynamoDB storage and requests.
- Amazon CloudWatch log ingestion and storage.

The DynamoDB backend uses on-demand billing. CloudWatch log retention is configured to limit unnecessary log storage.

## 10. Operational Considerations

Use AWS CLI and the designated AWS service workflows to manage the existing Project 07 infrastructure.

Secret value changes and credential rotation must be performed through AWS Secrets Manager and the rotation Lambda rather than by embedding credentials in Terraform configuration.

Review IAM permissions, KMS key policies, secret version stages, Lambda execution permissions, logging configuration, and audit events as part of ongoing security maintenance.