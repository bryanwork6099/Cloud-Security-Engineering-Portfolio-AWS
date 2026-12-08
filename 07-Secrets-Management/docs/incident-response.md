# Secrets Management — Credential Exposure and Incident Response

## 1. Purpose

This document defines the response procedures for suspected or confirmed credential exposure involving application secrets, passwords, API keys, access tokens, and other authentication material.

The objective is to contain unauthorized access, revoke compromised credentials, restore secure application operations, preserve audit evidence, and prevent recurrence.

The procedures use AWS Secrets Manager, AWS IAM, AWS KMS, AWS CloudTrail, and Amazon CloudWatch.

## 2. Potential Exposure Scenarios

Credential exposure can occur through:

- Hardcoded passwords or API keys in application source code.
- Credentials committed to public or private Git repositories.
- Environment files shared through unauthorized channels.
- Sensitive values printed in application or Lambda logs.
- Unauthorized access to AWS Secrets Manager.
- Compromised IAM users, roles, or workload identities.
- Unauthorized changes to secret versions or rotation configuration.
- Credentials embedded in deployment artifacts or CI/CD logs.

Treat credentials as compromised when unauthorized disclosure is reasonably suspected.

Removing an exposed credential from a file or repository does not invalidate the credential itself.

## 3. Incident Response Phases

The response follows these phases:

1. Identification
2. Containment
3. Credential Rotation and Recovery
4. Validation
5. Evidence Preservation
6. Post-Incident Review

## 4. Phase 1 — Identification

Identify the affected credential, application, AWS account, and associated resources.

Review relevant AWS CloudTrail events, including:

- `GetSecretValue`
- `DescribeSecret`
- `PutSecretValue`
- `UpdateSecret`
- `RotateSecret`
- `CreateSecret`
- `DeleteSecret`
- IAM policy and role changes
- KMS key policy changes

Review CloudWatch logs and application logs for unexpected access, authentication failures, or credential exposure.

Determine:

- Which secret or credential may be compromised.
- Which applications depend on it.
- Which identities can access it.
- Whether unauthorized retrieval or modification occurred.
- Whether the credential has been used by an unauthorized party.
- Whether other credentials may have been exposed through the same incident.

Do not copy sensitive credential values into incident tickets, reports, or investigation notes.

## 5. Phase 2 — Containment

Contain the incident while minimizing disruption to legitimate application operations.

Depending on the incident:

- Restrict access to the affected secret.
- Remove unauthorized IAM permissions.
- Disable or revoke compromised IAM access keys.
- Restrict compromised workload identities.
- Isolate affected application components where necessary.
- Suspend affected deployment workflows.
- Prevent further access to exposed configuration files or artifacts.

For Secrets Manager access, review and restrict the relevant IAM policies and resource policies.

For compromised IAM identities, revoke or replace affected credentials and review active sessions and role-assumption permissions.

Do not delete audit logs or destroy encryption keys during containment.

## 6. Phase 3 — Credential Rotation and Recovery

Generate a replacement credential using an approved secure process.

For credentials managed by AWS Secrets Manager:

1. Identify the affected secret.
2. Confirm the dependent application and backend.
3. Generate a new credential.
4. Update the backend authentication configuration.
5. Store the replacement credential in Secrets Manager.
6. Update dependent applications to use the replacement.
7. Validate authentication using the new credential.
8. Revoke or invalidate the compromised credential.
9. Confirm that the previous credential can no longer authenticate.

When using automated rotation, verify that the rotation function is operating against the correct secret and backend.

If automated rotation is unavailable or compromised, use an approved manual recovery procedure.

For database credentials, coordinate rotation with the database owner and application teams to avoid unnecessary service disruption.

## 7. Phase 4 — Validation

After containment and credential replacement, verify that the affected system is secure.

Validation activities include:

- Confirming that the replacement credential is stored in Secrets Manager.
- Confirming that authorized applications can authenticate.
- Confirming that the compromised credential is rejected.
- Confirming that unauthorized identities cannot retrieve the secret.
- Reviewing IAM policies and resource policies.
- Reviewing KMS key policies and permissions.
- Checking application logs for credential exposure.
- Checking CloudTrail for unexpected secret access.
- Checking CloudWatch for continued suspicious activity.
- Confirming that deployment workflows no longer reference the exposed credential.

Do not consider the incident resolved until the compromised credential has been invalidated or otherwise rendered unusable.

## 8. Phase 5 — Evidence Preservation

Preserve relevant evidence for investigation and audit purposes.

Potential evidence includes:

- CloudTrail event records.
- CloudWatch log streams.
- IAM policy versions and role configuration.
- Secrets Manager metadata and version information.
- Lambda execution records.
- Relevant CI/CD execution logs.
- Repository commit history and secret-scanning results.
- Incident timestamps and response actions.

Protect evidence from unauthorized modification.

Do not include actual passwords, API keys, access tokens, or complete secret values in screenshots or exported evidence.

## 9. AWS CLI Investigation Examples

The following commands retrieve metadata and audit events without retrieving secret values.

### 9.1 Inspect Secret Metadata

```powershell
aws secretsmanager describe-secret `
    --secret-id project07/app/database/credentials `
    --region ap-southeast-1 `
    --query "{Name:Name,ARN:ARN,LastChangedDate:LastChangedDate,RotationEnabled:RotationEnabled,LastRotatedDate:LastRotatedDate}" `
    --output json `
    --no-cli-pager
```

### 9.2 Review Secret-Related CloudTrail Events

```powershell
aws cloudtrail lookup-events `
    --region ap-southeast-1 `
    --lookup-attributes AttributeKey=EventSource,AttributeValue=secretsmanager.amazonaws.com `
    --max-results 50 `
    --output json `
    --no-cli-pager
```

Review the event names, timestamps, identities, and source addresses. Treat the event records as sensitive audit information and protect exported copies accordingly.

### 9.3 Review Rotation Lambda Errors

```powershell
aws logs filter-log-events `
    --log-group-name /aws/lambda/Project07-Secrets-Rotation `
    --region ap-southeast-1 `
    --filter-pattern "ERROR" `
    --output json `
    --no-cli-pager
```

Review the output for operational failures. Ensure that the Lambda implementation does not log secret values.

## 10. Phase 6 — Post-Incident Review

After containment and recovery:

- Identify the root cause.
- Determine the scope of credential exposure.
- Review the effectiveness of IAM and KMS controls.
- Review rotation configuration and failure handling.
- Improve application logging and error handling.
- Strengthen repository secret scanning.
- Review CI/CD identity and credential management.
- Update credential ownership and rotation procedures.
- Document lessons learned and corrective actions.

## 11. Prevention and Security Recommendations

- Store application credentials in AWS Secrets Manager.
- Use customer-managed KMS keys where required by the security design.
- Apply least-privilege IAM policies.
- Prefer IAM roles and short-lived credentials over long-lived access keys.
- Enable automated secret rotation where supported.
- Use repository secret scanning.
- Prevent sensitive values from entering logs and build artifacts.
- Monitor Secrets Manager management activity through CloudTrail.
- Review secret access permissions periodically.
- Maintain an established credential ownership and incident escalation process.

## 12. Incident Closure Criteria

An incident can be considered resolved when:

- The affected credential has been revoked or replaced.
- Unauthorized access has been contained.
- Legitimate application functionality has been restored.
- The replacement credential has been validated.
- IAM and KMS permissions have been reviewed.
- Relevant audit evidence has been preserved.
- Root cause and corrective actions have been documented.

## 13. Expected Outcome

These procedures provide a structured approach to investigating credential exposure, containing unauthorized access, rotating compromised credentials, restoring secure application operations, and improving long-term credential hygiene.