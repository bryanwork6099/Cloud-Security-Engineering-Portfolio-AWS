# Project 01 - IAM Cross-Account Trust Boundaries

## 1. Purpose

This document describes the trust boundaries and authorization flow in Project 01 - IAM Cross-Account Access.

It supports the Project 01 STRIDE threat model by showing how a source-account IAM identity obtains temporary access to a target-account IAM audit role.

Account identifiers are represented using sanitized placeholders. Sensitive configuration values are intentionally excluded.

## 2. Architecture Summary

The documented architecture contains:

- A source AWS account with a dedicated IAM user.
- A customer-managed policy restricting `sts:AssumeRole` to one target role.
- A target AWS account with a dedicated cross-account audit role.
- A trust policy identifying the source IAM user.
- An ExternalId condition in the target role trust policy.
- A dedicated read-only IAM managed policy.
- Temporary STS credentials with a maximum session duration of one hour.

The design uses two authorization checks: the source principal must have permission to assume the role, and the target role must trust the requesting principal under the required condition.

## 3. Cross-Account Trust Diagram

```mermaid
flowchart TB
    subgraph SOURCE["Source AWS Account - 111111111111"]
        USER["IAM User<br/>inno-bryan"]
        POLICY["Customer-Managed Policy<br/>Project01-AssumeCrossAccountAuditRole"]
        USER --> POLICY
    end

    subgraph AWSSTS["AWS Security Token Service"]
        REQUEST["AssumeRole Request<br/>Role ARN + ExternalId"]
        EVALUATION["Authorization Evaluation"]
        SESSION["Temporary STS Credentials<br/>Maximum 1-hour session"]

        REQUEST --> EVALUATION
        EVALUATION --> SESSION
    end

    subgraph TARGET["Target AWS Account - 222222222222"]
        TRUST["Project01-CrossAccountAuditRole<br/>Trust Policy"]
        CONDITION["Trusted source principal<br/>and ExternalId condition"]
        READONLY["Project01-IAMReadOnlyAuditPolicy"]
        API["IAM Read-Only Inspection APIs"]

        TRUST --> CONDITION
        CONDITION --> READONLY
        READONLY --> API
    end

    POLICY -->|"sts:AssumeRole permission"| REQUEST
    REQUEST -->|"Target role trust evaluation"| TRUST
    SESSION -->|"Assumed-role session"| READONLY

    DENY["Unauthorized IAM write operation<br/>iam:CreateRole"]
    DENY -.->|"AccessDenied"| READONLY
```

## 4. Trust Boundary Definitions

| Boundary ID | Boundary | Description | Security objective |
|---|---|---|---|
| TB-IAM-01 | Source identity boundary | Protects the initiating IAM user and its credentials | Prevent unauthorized identity use |
| TB-IAM-02 | Source authorization boundary | Restricts the source identity to one designated role | Prevent unnecessary role assumption |
| TB-IAM-03 | Cross-account STS boundary | Evaluates the role assumption request | Ensure both sides of the trust relationship authorize access |
| TB-IAM-04 | Target trust boundary | Restricts which source principal may assume the role | Prevent unauthorized cross-account access |
| TB-IAM-05 | Target permission boundary | Defines the actions available to the assumed role | Limit privileges to IAM inspection |
| TB-IAM-06 | Audit accountability boundary | Covers role-assumption and subsequent API activity | Support investigation and attribution |

## 5. Authorization Flow

1. The source IAM user authenticates to the source account.
2. AWS evaluates the source user's permission to call `sts:AssumeRole` on the designated target role.
3. The user submits an AssumeRole request containing the target role ARN and configured ExternalId.
4. AWS STS evaluates the target role trust policy.
5. The target role trust policy checks the trusted source principal and ExternalId condition.
6. If authorization succeeds, STS returns temporary credentials.
7. The caller uses the temporary credentials to access the target role.
8. The attached read-only IAM policy permits the documented IAM inspection operations.
9. Unauthorized write operations, including `iam:CreateRole`, are denied by the documented permission scope.

## 6. Authorization Control Matrix

| Control point | Expected restriction | Security purpose |
|---|---|---|
| Source IAM policy | `sts:AssumeRole` restricted to one target role | Limit the available cross-account access path |
| Target role trust policy | Trust restricted to the source IAM user | Limit trusted external identities |
| ExternalId condition | Required value must match | Add an additional trust condition |
| Target role permissions | Dedicated read-only IAM policy | Limit the assumed session's actions |
| Session duration | Maximum one hour | Limit the lifetime of temporary credentials |

ExternalId is an additional trust condition. It is not a substitute for authenticating the source principal and should not be treated as an independent authentication factor.

## 7. Security Validation Evidence

| Validation | Expected result | Documented result |
|---|---|---|
| AssumeRole with correct ExternalId | Role assumption succeeds | Passed |
| AssumeRole with incorrect ExternalId | Role assumption is denied | Passed |
| Assumed identity verification | Target role session is identified | Passed |
| IAM read-only inspection | Permitted IAM inspection action succeeds | Passed |
| IAM write attempt | `iam:CreateRole` is denied | Passed |
| Target role policy inventory | One attached managed policy and no inline policies | Verified |
| S3 ListBuckets | Access test outcome | Not verified; account was not signed up for S3 |

## 8. Threat Scenarios at Trust Boundaries

| Threat ID | Trust boundary | Threat scenario | Security consequence |
|---|---|---|---|
| IAM-01 | TB-IAM-01 | Source IAM credentials are compromised | Attacker may act as the authorized source identity |
| IAM-02 | TB-IAM-04 | Target trust policy is modified | Unauthorized principals may gain role access |
| IAM-03 | TB-IAM-03 | ExternalId is disclosed or misused | An attacker may satisfy the additional trust condition if they also control a trusted principal |
| IAM-04 | TB-IAM-05 | Read-only policy is modified or broader permissions are attached | Assumed sessions may gain excessive privileges |
| IAM-05 | TB-IAM-06 | Audit records are insufficient for attribution | Investigation and accountability are weakened |
| IAM-06 | TB-IAM-04 / TB-IAM-05 | Role or trust configuration is disrupted | Intended cross-account audit access becomes unavailable |

## 9. Important Limitations

- The diagram does not imply that MFA has been configured.
- CloudTrail alerting, centralized retention, and operational review are not established by the supplied Project 01 evidence.
- ExternalId is not represented as a secret authentication factor.
- The role is documented as a narrowly scoped IAM audit role, not as a general-purpose administrator role.
- Account identifiers and sensitive configuration values are sanitized or excluded.

## 10. Conclusion

Project 01 uses a two-sided authorization model to control cross-account role assumption. The source policy restricts the requesting identity to one target role, while the target trust policy restricts which principal may assume that role and requires an ExternalId condition.

The dedicated read-only policy limits the resulting session's capabilities. Source credential protection, trust-policy integrity, permission-change monitoring, and audit attribution remain important security considerations.

This document should be reviewed whenever the source principal, target role, trust policy, ExternalId condition, or attached permissions change.