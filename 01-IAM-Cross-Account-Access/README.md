# Project 01 - AWS IAM Cross-Account Access

## Overview

This project implements and validates a least-privilege cross-account IAM access pattern. An IAM principal in a source AWS account assumes a dedicated audit role in a separate target account. The target role requires an External ID and grants read-only IAM inspection permissions rather than administrative access.

**Implementation status:** Deployment, authorization testing, documentation, and evidence collection completed.

## Objectives

- Establish a source and target AWS account boundary.
- Allow one designated source IAM user to assume a dedicated role in the target account.
- Require an External ID in the target role's trust policy.
- Limit the target role to read-only IAM inspection actions.
- Verify legitimate access and explicitly test denied write access.
- Keep administrative bootstrap access separate from the project audit role.

## Architecture

See [architecture.mmd](./docs/architecture.mmd).

### Accounts and identities

| Component | Value |
|---|---|
| Source account | `111111111111` |
| Source principal | `arn:aws:iam::111111111111:user/inno-bryan` |
| Target account | `222222222222` |
| Target role | `Project01-CrossAccountAuditRole` |
| Target role ARN | `arn:aws:iam::222222222222:role/Project01-CrossAccountAuditRole` |
| Source-side policy | `Project01-AssumeCrossAccountAuditRole` |
| Target-side policy | `Project01-IAMReadOnlyAuditPolicy` |

The actual External ID is intentionally excluded from this repository. Temporary STS credentials, access keys, secret keys, session tokens, and local AWS configuration must also never be published.

## Security design

### 1. Source-side permission

The source IAM user has a customer-managed policy granting `sts:AssumeRole` only on the target role ARN. This limits which role the source principal can request.

### 2. Target role trust

The target role trust policy:

- Trusts the designated source IAM user ARN.
- Allows `sts:AssumeRole`.
- Requires an exact `sts:ExternalId` match.
- Uses a maximum session duration of 3,600 seconds.

### 3. Least-privilege permissions

The dedicated target role has exactly one attached customer-managed policy: `Project01-IAMReadOnlyAuditPolicy`. It contains read-only IAM inspection actions such as listing roles and retrieving IAM policy and identity metadata.

The dedicated role has no inline policies and does not have `AdministratorAccess`.

The target account's separate `OrganizationAccountAccessRole` is an organization bootstrap role. It is not the audit role used for least-privilege validation.

## Validation results

| Test | Expected result | Observed result |
|---|---|---|
| Assume target role with correct External ID | Allowed | PASS |
| Verify assumed identity in target account | Target account and dedicated role ARN | PASS |
| `iam:ListRoles` | Allowed | PASS |
| `iam:CreateRole` | Explicit `AccessDenied` | PASS |
| Assume role with incorrect External ID | Denied | PASS |
| Attached managed policy count | Exactly one read-only policy | PASS |
| Inline policies on dedicated role | None | PASS |
| S3 `ListBuckets` negative test | Explicit IAM `AccessDenied` | NOT VERIFIED - AWS returned `NotSignedUp` because the target account was not signed up for S3. This is not counted as an IAM authorization test. |

The `iam:CreateRole` negative test returned an explicit authorization failure because no identity-based policy allowed `iam:CreateRole`.

## Deployment summary

The environment was provisioned using AWS Organizations and AWS IAM. The project created a target member account, a dedicated cross-account audit role, a source-side assume-role policy, and a target-side read-only IAM policy.

STS temporary credentials were used to validate access. Sanitized CLI evidence is stored in [evidence/cli/](./evidence/cli/). Supporting screenshots are stored in [evidence/screenshots/](./evidence/screenshots/).

## Cost and cleanup

The demonstrated access pattern uses AWS Organizations, IAM, and STS. No EC2, NAT Gateway, load balancer, database, or other continuously running compute infrastructure was deployed for this project.

AWS account lifecycle and any service-specific charges should still be reviewed before teardown.

Do not close or remove the target account until project evidence and GitHub publication have been completed and verified. Keep the organization bootstrap role until the account teardown process is ready.

## Repository structure

```text
01-IAM-Cross-Account-Access/
|-- README.md
|-- docs/
|   |-- architecture.mmd
|-- evidence/
|   |-- cli/
|   |-- screenshots/
|-- scripts/
    |-- collect-evidence.ps1
```

## Evidence handling

Before publishing:

- Review account identifiers and redact them if you prefer not to disclose them publicly.
- Never publish AWS credentials or temporary STS credential fields.
- Do not publish the actual External ID.
- Review every evidence file and screenshot for tokens, secrets, and personal information.