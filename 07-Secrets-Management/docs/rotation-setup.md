# AWS Secrets Manager — Credential Rotation Setup

## 1. Purpose

This document describes the automated credential rotation architecture implemented with AWS Secrets Manager and AWS Lambda.

The rotation workflow generates new synthetic credentials, updates an isolated backend, validates the new credentials, and promotes the validated secret version.

The implementation follows the standard four-step AWS Secrets Manager rotation lifecycle.

The demonstration uses an isolated synthetic credential backend and does not modify existing portfolio RDS databases or their managed credentials.

## 2. Architecture Components

| Component | Responsibility |
|---|---|
| AWS Secrets Manager | Stores secret versions and coordinates rotation |
| AWS Lambda | Executes the rotation workflow |
| AWS IAM | Controls rotation execution permissions |
| AWS KMS | Encrypts secret values |
| Amazon DynamoDB | Stores the synthetic backend credential record |
| Amazon CloudWatch | Captures Lambda execution logs and errors |
| AWS CloudTrail | Records relevant Secrets Manager management events |

## 3. Secret Structure

The Project 07 secret uses the following identifier:

`project07/app/database/credentials`

Example JSON structure:

```json
{
  "username": "project07_application",
  "password": "SYNTHETIC-ONLY-EXAMPLE",
  "engine": "test-backend"
}
```

All demonstration credentials are synthetic.

Secret values must never be included in source code, Lambda log messages, Terraform outputs, or evidence screenshots.

## 4. Rotation Workflow

Secrets Manager uses four rotation steps.

### 4.1 createSecret

The Lambda function generates a new synthetic credential and stores it as a pending secret version.

The pending version is associated with the `AWSPENDING` staging label.

The function must be idempotent. If a pending version already exists for the rotation token, it should reuse that version rather than generating another credential.

### 4.2 setSecret

The Lambda function updates the synthetic backend with the pending credential.

The backend update must be performed only after verifying that the secret belongs to the expected Project 07 application and backend.

The function must not update unrelated records or credentials.

### 4.3 testSecret

The Lambda function validates that the pending credential works against the synthetic backend.

Validation should confirm that the backend accepts the new credential and that the expected application identity can authenticate.

The function should fail safely if validation is unsuccessful.

### 4.4 finishSecret

After successful validation, the Lambda function promotes the pending version to the current version.

Secrets Manager manages version staging labels, including:

- `AWSCURRENT`
- `AWSPENDING`
- `AWSPREVIOUS`

The previous current version becomes the previous version after successful promotion.

## 5. Lambda Execution Role

The rotation function uses a dedicated IAM execution role:

`Project07-Secrets-Rotation-Role`

The role should grant only the permissions required for:

- Reading the designated secret.
- Creating and updating the designated secret version.
- Retrieving the KMS-encrypted secret.
- Updating the isolated DynamoDB test record.
- Writing Lambda execution logs to its designated CloudWatch log group.

Permissions must be scoped to the Project 07 resources wherever the AWS service supports resource-level authorization.

The rotation role must not have administrative access to Secrets Manager, KMS, IAM, or unrelated DynamoDB resources.

## 6. Rotation Configuration

Configure Secrets Manager rotation to invoke the dedicated Lambda function.

The configuration should specify:

- The Project 07 secret.
- The Project 07 rotation Lambda function.
- The required rotation schedule.
- The appropriate rotation configuration for the synthetic backend.

The rotation function must be authorized for invocation by Secrets Manager.

The rotation implementation should validate the secret identifier and rotation token before performing any credential updates.

## 7. Failure Handling

Rotation must not promote a credential until the new credential has been successfully applied and validated.

| Failure Scenario | Expected Handling |
|---|---|
| Secret retrieval fails | Stop rotation and record a sanitized error |
| Pending version cannot be created | Stop rotation without changing the current version |
| Backend update fails | Keep the current version unchanged |
| Credential validation fails | Do not promote the pending version |
| Final version promotion fails | Report the failure and preserve sufficient state for investigation |
| Lambda execution times out | Investigate backend state before retrying |

Retries must be idempotent. Repeated invocation with the same rotation token must not create conflicting credentials or corrupt the backend state.

## 8. Monitoring and Auditing

Amazon CloudWatch captures Lambda execution logs, errors, and operational metrics.

Monitoring should cover:

- Lambda invocation errors.
- Lambda execution duration.
- Lambda throttling.
- Failed rotation attempts.
- Rotation completion.
- Unexpected invocation patterns.

AWS CloudTrail records relevant Secrets Manager management operations, including secret updates and rotation configuration changes.

Logs must not contain passwords, access tokens, complete secret JSON documents, or other sensitive credential material.

## 9. Rotation Validation

The rotation workflow should be validated against the isolated synthetic backend.

Validation should include:

1. Confirm that the initial secret version is current.
2. Initiate the rotation workflow.
3. Confirm that a pending version is created.
4. Confirm that the synthetic backend is updated.
5. Validate authentication using the pending credential.
6. Confirm successful promotion to `AWSCURRENT`.
7. Confirm that the previous version is retained with the appropriate staging label.
8. Confirm that the old credential is no longer accepted by the synthetic backend.
9. Review Lambda logs for errors without exposing secret values.
10. Review CloudTrail for the relevant management API events.

## 10. Security Considerations

- Use a dedicated Lambda execution role.
- Restrict access to the Project 07 secret.
- Restrict KMS permissions to the designated key.
- Validate the secret identifier and rotation token.
- Keep the rotation function idempotent.
- Avoid exposing credentials in logs or exception messages.
- Do not modify unrelated application secrets.
- Do not use existing portfolio database credentials for testing.
- Protect Lambda deployment packages and configuration.
- Review rotation failures before attempting recovery.

## 11. Production Considerations

A production database rotation implementation must coordinate the Secrets Manager rotation workflow with the actual database authentication mechanism.

The rotation function must verify that it is operating against the intended database, account, and application.

Applications must also handle credential refresh, connection-pool recycling, and authentication retries safely.

A synthetic DynamoDB backend demonstrates the rotation lifecycle but does not replace database-specific integration testing.

## 12. Expected Outcome

The rotation architecture demonstrates automated credential generation, backend synchronization, credential validation, version promotion, and auditability.

It provides a controlled foundation for implementing managed secret rotation in cloud-hosted applications.