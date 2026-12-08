# Secrets Management Migration Guide

## 1. Purpose

This guide describes how to migrate applications from insecure credential storage practices to centralized secrets management using AWS Secrets Manager.

The migration reduces the risk of credential exposure through source code, configuration files, shared environment files, and application logs.

The target architecture uses AWS Secrets Manager, AWS KMS, IAM roles, and runtime retrieval through Python and Boto3.

## 2. Common Insecure Credential Patterns

### 2.1 Hardcoded Credentials

Credentials embedded directly in application source code can be exposed through:

- Source code repositories.
- Developer workstations.
- Build artifacts.
- Application distribution packages.
- Code review systems.

Example:

```python
# INSECURE: Demonstration only. Never use real credentials.

DATABASE_USERNAME = "admin"
DATABASE_PASSWORD = "Example-Password-123"
DATABASE_HOST = "database.example.internal"
```

The credentials should be removed from the source code and stored in an approved secrets management service.

### 2.2 Shared Environment Files

Environment files can unintentionally expose credentials when they are committed to Git, copied between systems, or shared through messaging and file-sharing platforms.

Example:

```dotenv
# INSECURE: Demonstration only.

DATABASE_USERNAME=admin
DATABASE_PASSWORD=Example-Password-123
DATABASE_HOST=database.example.internal
```

Environment variables may still be appropriate for non-sensitive configuration. Sensitive values should be retrieved from Secrets Manager at runtime.

### 2.3 Credentials in Deployment Pipelines

Credentials embedded in CI/CD scripts, workflow files, or build configuration can be exposed through repository access, build logs, or pipeline artifacts.

Use workload identity and short-lived role credentials where supported. Grant pipeline identities access only to the secrets required for their deployment tasks.

## 3. Target Architecture

The migration replaces unmanaged credentials with:

| Security Component | Implementation |
|---|---|
| Secret storage | AWS Secrets Manager |
| Encryption | Customer-managed AWS KMS key |
| Application identity | Dedicated IAM role |
| Runtime retrieval | Python Boto3 Secrets Manager client |
| Credential rotation | AWS Lambda |
| Audit logging | AWS CloudTrail |
| Operational monitoring | Amazon CloudWatch |

## 4. Migration Procedure

### Step 1 — Identify Sensitive Values

Review application repositories, configuration files, deployment scripts, and runtime settings.

Identify:

- Database usernames and passwords.
- API keys and application tokens.
- Third-party service credentials.
- Service account credentials.
- Other reusable authentication secrets.

Do not copy discovered credentials into documentation or migration reports.

### Step 2 — Classify and Prioritize Secrets

Determine the sensitivity, application owner, affected systems, access requirements, and rotation requirements for each credential.

Prioritize credentials that are publicly exposed, shared across applications, privileged, or reused across environments.

### Step 3 — Establish Secure Secret Storage

Create an appropriately named secret in AWS Secrets Manager.

Use a structured JSON format where multiple related values must be stored together.

Example structure using synthetic values:

```json
{
  "username": "application_user",
  "password": "SYNTHETIC-ONLY-EXAMPLE",
  "engine": "test-backend"
}
```

Protect the secret using the approved customer-managed KMS key.

### Step 4 — Configure Application Identity

Assign the application a dedicated IAM role.

Grant only the required Secrets Manager retrieval permission for the designated secret.

Allow the required KMS decryption operation through the KMS key policy and IAM authorization model.

Avoid broad permissions such as unrestricted `secretsmanager:*` or `kms:*`.

### Step 5 — Update Application Code

Replace hardcoded credentials and direct environment-file dependencies with runtime retrieval through Boto3.

Example:

```python
import json
import boto3

SECRET_NAME = "project07/app/database/credentials"
AWS_REGION = "ap-southeast-1"

def get_application_secret():
    client = boto3.client(
        "secretsmanager",
        region_name=AWS_REGION
    )

    response = client.get_secret_value(
        SecretId=SECRET_NAME
    )

    return json.loads(response["SecretString"])


if __name__ == "__main__":
    secret = get_application_secret()

    # Pass credentials directly to the application
    # database or service client.
    #
    # Never print or log the secret dictionary.
    print("Application credentials retrieved successfully.")
```

The application should use its assigned IAM role or another approved AWS credential provider. Do not embed AWS access keys in the application.

### Step 6 — Validate Application Connectivity

Confirm that:

- The application identity can retrieve the designated secret.
- Unauthorized identities cannot retrieve the secret.
- The application can authenticate using the retrieved credentials.
- Secret values do not appear in application logs.
- KMS access is restricted to authorized operations.

### Step 7 — Rotate Exposed Credentials

If credentials were previously committed to source control, shared, or otherwise exposed, replacing the application code alone is insufficient.

Treat the credential as compromised.

Coordinate credential rotation with the system owner, update dependent applications, and verify that the previous credential can no longer authenticate.

Removing a credential from the latest Git commit does not guarantee removal from repository history, forks, caches, or previously downloaded copies.

### Step 8 — Remove Insecure Credential Storage

After the application has migrated and validation is successful:

- Remove obsolete credentials from source files.
- Remove sensitive environment files from repositories.
- Restrict access to old configuration backups.
- Review CI/CD variables and pipeline configuration.
- Remove obsolete credentials from deployment artifacts where possible.
- Update `.gitignore` and secret-scanning controls.

Preserve required audit records and follow organizational retention requirements.

## 5. CI/CD Integration

CI/CD workflows should use approved workload identity mechanisms, such as an AWS IAM role assumed through an authorized federation mechanism.

The pipeline should:

1. Authenticate using short-lived credentials.
2. Retrieve only the secrets required for its task.
3. Avoid exposing secret values in pipeline output.
4. Avoid embedding secrets in build artifacts.
5. Restrict deployment permissions by environment.
6. Record relevant deployment and secret access activity.

Repository secret scanning should be integrated into development and deployment workflows.

## 6. Validation Checklist

- [ ] Sensitive credentials are absent from application source code.
- [ ] Sensitive environment files are excluded from version control.
- [ ] Application credentials are stored in Secrets Manager.
- [ ] Secrets are encrypted using the designated KMS key.
- [ ] Application IAM permissions follow least privilege.
- [ ] Runtime secret retrieval works.
- [ ] Unauthorized retrieval is denied.
- [ ] Secret values are excluded from application logs.
- [ ] Credential rotation is validated.
- [ ] Exposed credentials are replaced and revoked.
- [ ] CI/CD workflows use approved identity mechanisms.
- [ ] Repository secret scanning is enabled.

## 7. Operational Recommendations

Review secret ownership, access policies, rotation schedules, and application dependencies periodically.

Use secret caching where appropriate to reduce API requests, while ensuring the application can refresh credentials after rotation.

For production systems, coordinate rotation with application connection pools, database authentication behavior, deployment procedures, and rollback requirements.

## 8. Expected Outcome

The migration establishes centralized credential management, reduces hardcoded secret exposure, improves access control, and provides a controlled foundation for automated credential rotation and security auditing.