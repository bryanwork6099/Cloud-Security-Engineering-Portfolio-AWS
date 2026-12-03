# Screenshot Evidence

This directory contains visual evidence for Project 01: IAM Cross-Account Access.

| File | Description | Evidence type |
|---|---|---|
| `01-organizations-accounts.png` | AWS Organizations showing the management and target accounts as ACTIVE | AWS Console |
| `02-target-role-trust-policy.png` | Sanitized trust policy for Project01-CrossAccountAuditRole, showing the trusted source IAM user and External ID condition | AWS CLI configuration output |
| `03-target-role-permissions.png` | Attached Project01-IAMReadOnlyAuditPolicy and its IAM read-only permissions | AWS CLI configuration output |
| `04-source-assume-role-policy.png` | Source IAM user's scoped sts:AssumeRole permission | AWS Console |
| `05-positive-iam-read-test.png` | Successful IAM ListRoles read operation using the assumed audit role | PowerShell / AWS CLI |
| `06-negative-iam-write-test.png` | IAM CreateRole operation denied with AccessDenied | PowerShell / AWS CLI |
| `07-invalid-external-id-test.png` | AssumeRole request rejected when an incorrect External ID is supplied | PowerShell / AWS CLI |

## Security and evidence handling

- The actual External ID must not appear in published screenshots.
- AWS access keys, secret keys, session tokens, and passwords must not be included.
- Account email addresses should be masked in public screenshots.
- The target role trust policy screenshot uses sanitized evidence.
- CLI output is retained alongside screenshots in `../cli/`.

Screenshots are supporting evidence. The corresponding CLI JSON and text files provide the underlying configuration and test output.