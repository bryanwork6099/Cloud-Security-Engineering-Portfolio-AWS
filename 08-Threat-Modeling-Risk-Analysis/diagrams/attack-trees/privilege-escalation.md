# Attack Tree - Unauthorized Privilege Escalation

## 1. Purpose

This attack tree examines potential paths an attacker could use to gain permissions beyond their intended authorization in the three architectures covered by Project 08:

- Project 01 - IAM Cross-Account Access
- Project 02 - VPC Infrastructure as Code
- Project 03 - CI/CD Security Pipeline

It focuses on identity compromise, excessive permissions, trust-policy changes, workload credentials, and pipeline authorization.

These scenarios are analytical possibilities, not claims that privilege escalation has occurred or that penetration testing has been performed.

## 2. Attack Objective

**Root Goal:** Obtain unauthorized privileges or access to resources beyond the attacker's intended authorization.

## 3. Attack Tree Diagram

```mermaid id="privesc"
flowchart TD
    ROOT{"Obtain unauthorized privileges"}

    ROOT --> A["Exploit IAM authorization"]
    ROOT --> B["Compromise cross-account trust"]
    ROOT --> C["Abuse workload permissions"]
    ROOT --> D["Compromise CI/CD permissions"]

    A --> A1["Compromise an authorized identity"]
    A --> A2["Exploit excessive IAM permissions"]
    A --> A3["Exploit weak policy governance"]
    A1 --> A4["Perform unauthorized privileged actions"]
    A2 --> A4
    A3 --> A4

    B --> B1["Compromise source-account identity"]
    B --> B2["Modify target role trust policy"]
    B --> B3["Broaden target role permissions"]
    B1 --> B4["Obtain unauthorized role session"]
    B2 --> B4
    B3 --> B4

    C --> C1["Compromise application instance"]
    C --> C2["Abuse instance-role permissions"]
    C --> C3["Obtain administrative session access"]
    C1 --> C4["Use workload identity beyond intended scope"]
    C2 --> C4
    C3 --> C4

    D --> D1["Modify workflow configuration"]
    D --> D2["Abuse excessive token permissions"]
    D --> D3["Compromise repository governance"]
    D1 --> D4["Influence privileged pipeline activity"]
    D2 --> D4
    D3 --> D4

    A4 --> IMPACT["Unauthorized privilege obtained"]
    B4 --> IMPACT
    C4 --> IMPACT
    D4 --> IMPACT

    IMPACT --> RESULT["Unauthorized resource access,<br/>configuration changes, or data exposure"]
```

## 4. Attack Path Analysis

### Path A - IAM Authorization Abuse

**Entry condition:** An attacker compromises an IAM identity or finds excessive permissions in an existing identity policy.

**Potential progression:**

1. Obtain access to an authorized IAM identity.
2. Identify permissions beyond the identity's intended responsibilities.
3. Attempt to use those permissions to access additional resources or change authorization.
4. Obtain capabilities beyond the original access scope.

**Existing controls in Project 01:**

- The source IAM policy restricts role assumption to one designated target role.
- The target trust policy identifies the trusted source IAM user.
- An ExternalId condition is required.
- The target role uses a dedicated read-only IAM policy.
- Validation confirmed that `iam:CreateRole` is denied.

**Residual concern:** Compromise of the source identity remains a risk. Changes to source or target policies could also weaken the intended restrictions.

### Path B - Cross-Account Trust Compromise

**Entry condition:** An attacker gains control of the source identity or obtains the ability to modify target role trust or permissions.

**Potential progression:**

1. Compromise a trusted source identity or an administrative identity.
2. Attempt to weaken the target role trust relationship or its conditions.
3. Attempt to broaden the target role's permissions.
4. Obtain a role session with unauthorized capabilities.

**Existing controls in Project 01:**

- Source-side role assumption is restricted to one target role.
- Target-side trust identifies the source IAM user and requires an ExternalId condition.
- The target role has one attached managed read-only policy and no inline policies.
- The maximum session duration is one hour.

**Residual concern:** The ExternalId condition does not replace identity authentication or administrative change controls. Trust-policy and permission changes require ongoing governance.

### Path C - Workload Permission Abuse

**Entry condition:** An attacker compromises an application workload or an identity authorized to administer it.

**Potential progression:**

1. Compromise an application instance or administrative identity.
2. Attempt to obtain or misuse the instance role or administrative session.
3. Identify AWS permissions available to the compromised identity.
4. Attempt to access resources or perform actions beyond the attacker's intended scope.

**Existing controls in Project 02:**

- EC2 instances have no public IPv4 addresses.
- IMDSv2 is required.
- SSM Session Manager is used instead of direct SSH.
- Security groups restrict application and database communication.
- Database access is limited to the application security group.

**Residual concern:** Private networking does not prevent misuse of an authorized workload identity. Instance-role and SSM permissions remain important privilege boundaries.

### Path D - CI/CD Permission Abuse

**Entry condition:** An attacker gains repository access or can modify workflow configuration.

**Potential progression:**

1. Modify source code or workflow configuration.
2. Attempt to exploit workflow permissions or an overprivileged token.
3. Influence pipeline execution or build behavior.
4. Attempt to obtain access beyond the intended repository or pipeline scope.

**Existing controls in Project 03:**

- Global GitHub Actions permissions are restricted to `contents: read`.
- Third-party actions are pinned to full commit SHAs.
- Automated security checks are defined.
- The documented workflow has no AWS deployment stage or AWS credential flow.

**Residual concern:** Branch protection, required status checks, hosted workflow execution, and merge-blocking behavior are unverified.

## 5. Security Control Mapping

| Attack path | Existing control | Additional recommended protection |
|---|---|---|
| IAM authorization abuse | Narrow source policy and target read-only policy | Periodic IAM access reviews and policy-change monitoring |
| Cross-account trust compromise | Trusted principal and ExternalId condition | Monitor trust-policy changes and review role assumptions |
| Workload permission abuse | Private instances, IMDSv2, restricted security groups | Review instance-role permissions and monitor SSM sessions |
| CI/CD permission abuse | `contents: read`, SHA-pinned actions | Verify branch protection and required checks; minimize job-level permissions |
| Privileged identity compromise | Documented authorization restrictions | Enforce MFA where appropriate and monitor identity activity |

## 6. Risk Assessment Considerations

The following scenarios should be prioritized in the consolidated risk register:

- Compromise of an IAM identity with authorization to assume a cross-account role.
- Unauthorized modification of trust policies or role permissions.
- Excessive permissions assigned to application instance roles.
- Unauthorized administrative access through Systems Manager.
- Workflow modification or misuse of repository tokens.
- Insufficient monitoring of privileged configuration changes.

Numerical risk scores are maintained centrally using the portfolio's Likelihood × Impact methodology.

## 7. Detection and Investigation Considerations

Relevant evidence may include:

- CloudTrail records for IAM policy, role, and trust-policy changes.
- CloudTrail records for `sts:AssumeRole`.
- IAM access and policy inventories.
- Systems Manager session activity.
- EC2 instance-role configuration.
- GitHub repository audit events.
- GitHub Actions workflow changes and execution logs.

The availability of a logging service does not by itself establish that alerts, retention, or operational review are configured.

## 8. Assumptions and Limitations

- The attack paths are hypothetical threat scenarios.
- No privilege-escalation penetration test is claimed.
- Project 01 validation established that `iam:CreateRole` was denied under the tested assumed-role session.
- Project 02 controls are limited to documented architecture and validation evidence.
- Project 03 hosted workflow execution and repository branch protection remain unverified.
- Recommended protections are not represented as implemented unless separately validated.

## 9. Conclusion

Privilege escalation risk spans identity authorization, cross-account trust, workload permissions, and CI/CD governance.

The three projects apply least-privilege permissions, trust restrictions, network segmentation, restricted workflow permissions, and automated security checks to reduce these risks.

Ongoing IAM reviews, trust-policy change monitoring, workload permission reviews, and verified repository governance are important to maintaining these boundaries.