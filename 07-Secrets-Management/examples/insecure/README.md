# Insecure Credential Handling Examples

## 1. Purpose

This directory demonstrates common insecure credential-handling practices that can expose application credentials and increase the risk of unauthorized access.

The examples are intentionally insecure and are provided for educational and security-awareness purposes only.

All credentials shown in these examples are synthetic placeholders. Never replace them with real credentials or use these patterns in production applications.

## 2. Hardcoded Credentials

The `hardcoded-creds.py` example demonstrates credentials embedded directly in application source code.

### Security Risks

- Credentials become part of source code and version history.
- Repository access can expose sensitive authentication material.
- Credentials may be copied into build artifacts and deployment packages.
- Credential rotation requires source-code changes and redeployment.
- Multiple developers or applications may unintentionally share credentials.

### Recommended Remediation

Store credentials in AWS Secrets Manager and retrieve them at runtime using an authorized IAM role and Boto3.

## 3. Shared Environment Files

Environment files are frequently used to configure applications, but storing reusable credentials in shared or version-controlled files introduces security risks.

### Security Risks

- Sensitive values may be committed to Git.
- Files may be copied between developers and environments.
- Access permissions may be broader than necessary.
- Credentials may remain in backups and historical repository commits.
- Rotation and ownership become difficult to manage.

### Recommended Remediation

Use environment variables for non-sensitive configuration where appropriate. Retrieve sensitive credentials securely from AWS Secrets Manager.

Ensure sensitive environment files are excluded from version control.

## 4. Secure Alternatives

| Insecure Practice | Recommended Alternative |
|---|---|
| Hardcoded passwords | AWS Secrets Manager |
| API keys in source code | Centralized secrets storage |
| Shared credential files | Runtime secret retrieval |
| Long-lived AWS access keys | IAM roles and temporary credentials |
| Manual password replacement | Controlled credential rotation |
| Unrestricted application permissions | Least-privilege IAM policies |
| Credentials in application logs | Sanitized logging |

## 5. Security Testing

The examples can be used to demonstrate how insecure credential patterns are identified during code review and repository scanning.

Recommended checks include:

- Reviewing source files for hardcoded passwords and tokens.
- Scanning repositories for exposed credentials.
- Verifying that sensitive environment files are excluded from Git.
- Reviewing application logs for accidental credential disclosure.
- Confirming that secure applications retrieve credentials through approved identity mechanisms.

## 6. Important Warning

These examples are not production-ready implementations.

Do not use real AWS access keys, database passwords, API tokens, or other reusable credentials in the example files.

If a real credential is accidentally committed or exposed, treat it as compromised and follow the credential incident response procedure.