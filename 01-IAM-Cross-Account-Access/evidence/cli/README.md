# CLI Evidence

This directory contains sanitized AWS CLI output supporting Project 01 validation.

## Evidence index

| File | Description |
|---|---|
| `00-active-identity.json` | Active assumed-role identity in the target account |
| `01-target-role-trust-policy-SANITIZED.json` | Target role trust policy with External ID redacted |
| `02-target-read-only-permissions.json` | Target role's read-only IAM permissions |
| `03-target-role-attached-policies.json` | Attached managed policy list |
| `04-target-role-inline-policies.json` | Inline policy list, expected to be empty |
| `05-positive-iam-read-test.txt` | Successful IAM ListRoles operation |
| `06-source-identity.json` | Original source IAM identity |
| `07-source-assume-role-policy.json` | Source policy scoped to the target role |
| `08-invalid-external-id-test.txt` | AccessDenied result for an incorrect External ID |
| `09-iam-create-role-denied.txt` | AccessDenied result for an unauthorized IAM write operation |

## Security handling

Never save or publish:

- `AccessKeyId`, `SecretAccessKey`, or `SessionToken`.
- The actual External ID.
- AWS CLI credentials or configuration files.
- Passwords, private keys, or browser session data.

The target role trust policy evidence uses a redacted External ID.

The S3 `NotSignedUp` response is not proof of IAM `AccessDenied` and is not presented as a successful authorization test.

All evidence should be reviewed for sensitive information before publication.