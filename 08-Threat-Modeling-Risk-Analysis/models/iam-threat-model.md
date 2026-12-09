# Project 01 - IAM Cross-Account Access Threat Model

## 1. Assessment Overview

**System:** Project 01 - IAM Cross-Account Access
**Assessment Type:** Architecture-specific STRIDE threat model
**Primary Security Objectives:** Authentication, authorization, accountability, and protection of cross-account access.

This model assesses the documented cross-account access arrangement between a source AWS account and a target AWS account. Account identifiers are represented using sanitized placeholders.

## 2. Architecture and Components

The documented design contains:

- A source-account IAM user, `inno-bryan`.
- A customer-managed source policy, `Project01-AssumeCrossAccountAuditRole`.
- A narrowly scoped `sts:AssumeRole` permission for one target role.
- A target-account role, `Project01-CrossAccountAuditRole`.
- A trust policy identifying the source IAM user and requiring the expected `sts:ExternalId`.
- A target managed policy, `Project01-IAMReadOnlyAuditPolicy`.
- Temporary STS credentials with a maximum session duration of one hour.
- Read-only IAM inspection actions, including `ListRoles`, `GetRole`, and `GetPolicy`.

The source policy and target trust policy form separate authorization checks. The source principal must be permitted to request the role, and the target role must trust that principal under the required condition.

## 3. Trust Boundaries and Sensitive Assets

| Boundary | Description | Security significance |
|---|---|---|
| TB-IAM-01 | Source account identity boundary | Protects the initiating IAM identity and its credentials |
| TB-IAM-02 | Cross-account STS boundary | Controls whether the source identity can obtain a target-account session |
| TB-IAM-03 | Target role authorization boundary | Limits the actions available after role assumption |
| TB-IAM-04 | Audit activity boundary | Covers attribution and investigation of role assumption and API activity |

Sensitive assets include source IAM credentials, temporary STS credentials, trust-policy configuration, ExternalId configuration, target-account IAM metadata, and audit records.

## 4. Data and Authorization Flow

1. The source IAM user authenticates to the source account.
2. The source policy permits `sts:AssumeRole` only for the designated target role.
3. The caller requests role assumption and supplies the configured ExternalId.
4. AWS STS evaluates the caller's permission and the target role trust policy.
5. If both checks succeed, STS returns temporary credentials.
6. The target role session uses the attached read-only IAM policy to perform permitted inspection operations.
7. Unauthorized write operations, such as `iam:CreateRole`, are denied by the documented permission scope.

## 5. Existing Security Controls and Evidence

| Control | Documented implementation | Evidence status |
|---|---|---|
| Source permission scope | AssumeRole permission restricted to one target role | Validated in Project 01 documentation |
| Target trust restriction | Trust policy identifies the source IAM user | Validated in Project 01 documentation |
| ExternalId condition | Target trust policy requires the expected ExternalId | Validated; incorrect value was denied |
| Target permissions | Dedicated read-only IAM managed policy | Validated; IAM write operation was denied |
| Temporary credentials | STS session with maximum duration of one hour | Documented |
| Policy separation | Target role has one attached managed policy and no inline policy | Validated in Project 01 documentation |
| Audit attribution | CloudTrail is an AWS service available for account API activity | Event coverage and operational review are not established by the supplied Project 01 evidence |

The S3 ListBuckets test was not verified because the account was not signed up for S3. This model does not treat S3 access as a validated capability.

## 6. STRIDE Threat Analysis

### IAM-01 - Compromise of the Source IAM Credentials

**STRIDE:** Spoofing, Elevation of Privilege, Information Disclosure

**Scenario:** An attacker obtains the source IAM user's credentials through phishing, malware, endpoint compromise, or accidental disclosure. The attacker attempts to use the legitimate identity to request the target role.

**Potential impact:** Unauthorized access to target-account IAM metadata and any other actions available to the compromised principal.

**Existing controls:** Source policy restricts role assumption to one target role; target trust policy identifies the source principal and requires ExternalId; target role is read-only; session duration is limited to one hour.

**Inherent risk:** Likelihood 4 × Impact 5 = **20 Critical**.

**Residual risk:** Likelihood 3 × Impact 5 = **15 High**.

**Rationale:** The role and permission restrictions reduce the actions available to stolen credentials, but they do not prevent an attacker who controls the source identity from attempting legitimate role assumption. The supplied evidence does not establish phishing-resistant MFA or source credential lifecycle controls.

**Recommended mitigation:** Enforce MFA for the source identity where supported by the access design, use strong credential hygiene, monitor unusual authentication and role-assumption activity, and prefer short-lived federated credentials over long-lived IAM user credentials where feasible.

### IAM-02 - Weakening or Unauthorized Modification of the Target Trust Policy

**STRIDE:** Tampering, Elevation of Privilege

**Scenario:** A principal with excessive target-account permissions modifies the role trust policy to trust an unauthorized principal or removes the ExternalId condition.

**Potential impact:** Unauthorized cross-account access to the target role.

**Existing controls:** The documented trust policy restricts the trusted source principal and requires the expected ExternalId.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** The restrictive trust policy reduces exposure while correctly configured. It cannot prevent a sufficiently privileged administrator from changing the policy. The supplied Project 01 evidence does not establish an independent approval or alerting control for trust-policy changes.

**Recommended mitigation:** Restrict role trust-policy modification permissions, require reviewed change control, alert on changes to sensitive role trust policies, and periodically compare deployed trust configuration with an approved baseline.

### IAM-03 - ExternalId Disclosure or Misuse

**STRIDE:** Spoofing, Information Disclosure

**Scenario:** The ExternalId is exposed in source code, logs, configuration, or support material. An attacker attempts to reuse it when requesting role assumption.

**Potential impact:** The attacker may satisfy the ExternalId condition if they also obtain or control an otherwise trusted source principal.

**Existing controls:** The target trust policy requires both the specified source principal and the expected ExternalId.

**Inherent risk:** Likelihood 3 × Impact 4 = **12 High**.

**Residual risk:** Likelihood 2 × Impact 4 = **8 Medium**.

**Rationale:** The ExternalId is an additional trust condition, not a substitute for principal authentication or authorization. Disclosure alone should not satisfy the source-principal restriction.

**Recommended mitigation:** Avoid exposing ExternalId values unnecessarily, restrict access to configuration containing them, and review trust-policy conditions whenever the integration changes.

### IAM-04 - Excessive Permissions Attached to the Target Role

**STRIDE:** Elevation of Privilege, Tampering

**Scenario:** An administrator attaches broader permissions to the target role, or modifies the read-only policy to include unintended write actions.

**Potential impact:** A compromised source identity or target session gains greater access to the target account than intended.

**Existing controls:** The role uses a dedicated read-only managed policy. Project documentation records one attached policy, no inline policy, successful read-only IAM inspection, and denial of `iam:CreateRole`.

**Inherent risk:** Likelihood 3 × Impact 4 = **12 High**.

**Residual risk:** Likelihood 2 × Impact 4 = **8 Medium**.

**Rationale:** The documented permission scope reduces the current session's capabilities. Future policy changes or attachment changes could weaken that restriction.

**Recommended mitigation:** Review effective permissions periodically, alert on policy attachment and modification events, and retain negative authorization tests for representative write actions.

### IAM-05 - Insufficient Attribution of Cross-Account Activity

**STRIDE:** Repudiation

**Scenario:** Investigation cannot reliably reconstruct who initiated role assumption, which session performed an action, or whether suspicious activity originated from the expected source principal.

**Potential impact:** Delayed incident response, incomplete investigations, and reduced accountability.

**Existing controls:** The architecture uses a named source principal and STS role sessions. CloudTrail is available as the AWS API audit service, but Project 01 evidence does not establish complete event review or a dedicated alerting process.

**Inherent risk:** Likelihood 3 × Impact 3 = **9 Medium**.

**Residual risk:** Likelihood 3 × Impact 3 = **9 Medium**.

**Rationale:** Identity separation supports attribution, but the supplied evidence does not establish monitoring coverage, alerting, retention, or an operational investigation process.

**Recommended mitigation:** Verify CloudTrail coverage for relevant accounts and regions, monitor `AssumeRole` and IAM policy/trust changes, and retain records that allow the source identity and assumed-role session to be correlated.

### IAM-06 - Disruption of Cross-Account Audit Access

**STRIDE:** Denial of Service

**Scenario:** An authorized or compromised administrator disables the role, changes its trust relationship, removes its policy, or otherwise prevents intended audit access.

**Potential impact:** Loss of cross-account inspection capability and delayed security review.

**Existing controls:** The design separates the source and target permissions and uses a dedicated target role. No independent recovery or alerting mechanism is established by the supplied evidence.

**Inherent risk:** Likelihood 2 × Impact 3 = **6 Medium**.

**Residual risk:** Likelihood 2 × Impact 3 = **6 Medium**.

**Rationale:** The dedicated role limits the scope of the integration, but does not guarantee its availability or provide a documented recovery mechanism.

**Recommended mitigation:** Monitor changes to the role and its policies, document an authorized recovery procedure, and periodically test the audit access path.

## 7. Important Exclusions and Limitations

- The model does not assume that MFA is enabled because this was not established by the supplied Project 01 evidence.
- The model does not assume that CloudTrail alerts or centralized retention are configured for this project.
- The model does not assume that the ExternalId is secret enough to serve as an authentication factor.
- The model does not claim that the target role provides broad account-wide read access.
- The source and target account IDs and ExternalId value are intentionally excluded from this document.

## 8. Assessment Conclusion

The documented design applies a useful two-sided cross-account authorization model: the source principal is restricted to one role, and the target role trusts a specific source principal with an ExternalId condition. The attached permission set is narrowly scoped to IAM inspection.

The most important residual concerns are source credential compromise, unauthorized trust or permission changes, and the lack of established evidence for operational monitoring and MFA enforcement. These should remain visible in the consolidated risk register.