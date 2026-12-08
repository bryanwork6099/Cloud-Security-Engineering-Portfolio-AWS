# Secure Secrets Management Examples

## 1. Purpose

This directory contains secure application and automation examples demonstrating centralized secrets management with AWS Secrets Manager.

The examples demonstrate how applications retrieve credentials dynamically using Python and Boto3, and how AWS Lambda coordinates automated credential rotation.

All demonstration credentials are synthetic.

## 2. Secrets Manager Client

File: `secrets-manager-client.py`

The application client demonstrates:

- Retrieving a designated secret from AWS Secrets Manager.
- Using Boto3 with an authorized AWS identity.
- Parsing structured JSON secret values.
- Keeping credentials out of application source code.
- Avoiding the disclosure of secret values through application logs.

### Security Controls

- The application uses an IAM role or another approved AWS credential provider.
- Access is restricted to the designated Project 07 secret.
- KMS decryption is authorized through the configured IAM and KMS policies.
- Secret values are not printed or logged.
- Secret retrieval can use a controlled cache to reduce unnecessary API requests.

## 3. Rotation Lambda

File: `rotation-lambda.py`

The rotation function demonstrates the standard AWS Secrets Manager rotation lifecycle.

| Rotation Step | Responsibility |
|---|---|
| `createSecret` | Generates and stores a pending synthetic credential |
| `setSecret` | Updates the isolated synthetic backend |
| `testSecret` | Validates the pending credential |
| `finishSecret` | Promotes the validated version to the current version |

### Security Controls

- Dedicated Lambda execution role.
- Resource-scoped Secrets Manager permissions.
- Restricted KMS permissions.
- Validation of the expected secret identifier.
- Rotation-token and staging-label validation.
- Idempotent processing of rotation requests.
- Sanitized error handling.
- No credential values in execution logs.

## 4. Application Retrieval Pattern

Applications should retrieve secrets at runtime instead of embedding credentials in source code or configuration files.

The application should:

1. Authenticate to AWS through an approved identity.
2. Request the designated secret.
3. Parse the returned secret structure.
4. Pass credentials to the required application client.
5. Avoid logging or exposing sensitive values.
6. Refresh cached credentials when appropriate.

## 5. Rotation Design Considerations

Rotation operations must be coordinated with the backend authentication mechanism.

The new credential should not become current until the backend update and authentication test succeed.

The rotation implementation should handle repeated invocations safely and preserve the previous working credential version when validation fails.

The synthetic backend demonstrates the rotation process without changing existing portfolio databases.

## 6. Testing Recommendations

- Confirm authorized secret retrieval.
- Confirm unauthorized retrieval is denied.
- Confirm application logs contain no secret values.
- Validate JSON parsing and error handling.
- Execute the four rotation stages.
- Confirm correct staging-label transitions.
- Test failed backend updates.
- Test invalid rotation tokens.
- Confirm retry behavior is idempotent.
- Review CloudTrail and CloudWatch records.

## 7. Implementation Requirements

- Python 3.
- Boto3.
- AWS Secrets Manager.
- AWS IAM.
- AWS KMS.
- AWS Lambda.
- Amazon DynamoDB for the synthetic test backend.

## 8. Security Warning

The examples must use synthetic credentials and the dedicated Project 07 resources.

Do not use existing production credentials, existing portfolio secrets, or credentials belonging to other projects.

Never print complete secret responses or include secret values in source control, screenshots, command output, or documentation.