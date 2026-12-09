# Threat Model Assessment Template

## 1. Assessment Overview

**System / Project:** [Project name]
**Assessment ID:** [Unique identifier]
**Assessment Date:** [YYYY-MM-DD]
**Assessment Owner:** [Name or role]
**Review Date:** [YYYY-MM-DD]
**Assessment Version:** [Version]
**Assessment Status:** [Draft / Reviewed / Approved]

### 1.1 Assessment Purpose

Describe the system being assessed, the reason for the assessment, and the security objectives.

### 1.2 Assessment Scope

**In scope:**
- [System components]
- [AWS services]
- [Identity and access paths]
- [Network boundaries]
- [Data flows]
- [Relevant operational processes]

**Out of scope:**
- [Excluded systems]
- [Excluded integrations]
- [Excluded environments]
- [Other limitations]

### 1.3 Assumptions and Limitations

Document assumptions, dependencies, missing evidence, and any limitations that could affect the assessment.

Do not treat unverified controls or planned improvements as implemented security controls.

---

## 2. System Architecture

### 2.1 Architecture Description

Describe the system architecture, major components, AWS services, external dependencies, and relationships between components.

### 2.2 Component Inventory

| Component ID | Component | Purpose | Security relevance |
|---|---|---|---|
| C-01 | [Component] | [Purpose] | [Security relevance] |
| C-02 | [Component] | [Purpose] | [Security relevance] |

### 2.3 Architecture Diagram

Insert or reference the architecture diagram.

```mermaid
flowchart TD
    A["External User"] --> B["Entry Point"]
    B --> C["Application Component"]
    C --> D["Data Store"]
```

Replace the example with the actual architecture. Do not include components that are not part of the assessed system.

---

## 3. Trust Boundaries

Identify where trust changes between users, systems, accounts, networks, services, and administrative roles.

| Boundary ID | Boundary | Description | Security significance |
|---|---|---|---|
| TB-01 | [Boundary] | [Description] | [Security significance] |
| TB-02 | [Boundary] | [Description] | [Security significance] |

### 3.1 Trust Boundary Considerations

For each boundary, consider:

- Authentication requirements.
- Authorization enforcement.
- Data confidentiality and integrity.
- Network access restrictions.
- Administrative privileges.
- Logging and accountability.
- External service dependencies.

---

## 4. Data Flow Analysis

Describe how data enters, moves through, and leaves the system.

### 4.1 Data Flow Steps

1. [Initial event or request]
2. [Authentication or authorization]
3. [Processing component]
4. [Data storage or external service]
5. [Response, output, or audit event]

### 4.2 Data Flow Inventory

| Flow ID | Source | Destination | Data or protocol | Security consideration |
|---|---|---|---|---|
| DF-01 | [Source] | [Destination] | [Data/protocol] | [Consideration] |
| DF-02 | [Source] | [Destination] | [Data/protocol] | [Consideration] |

### 4.3 Data Classification

| Data asset | Classification | Location | Protection requirement |
|---|---|---|---|
| [Asset] | [Public / Internal / Confidential / Restricted] | [Location] | [Requirement] |

---

## 5. Asset Identification

Identify the assets requiring protection.

| Asset ID | Asset | Security objective | Potential consequence of compromise |
|---|---|---|---|
| A-01 | [Asset] | [Confidentiality / Integrity / Availability] | [Consequence] |
| A-02 | [Asset] | [Security objective] | [Consequence] |

Consider:

- Identity credentials and temporary tokens.
- Sensitive data and database records.
- Encryption keys and secrets.
- Source code and infrastructure configuration.
- Network and access-control configuration.
- Logs, evidence, and audit records.
- Service availability and recovery capability.

---

## 6. STRIDE Threat Identification

Use STRIDE to identify threats affecting each component, data flow, and trust boundary.

| STRIDE category | Threat question |
|---|---|
| Spoofing | Can an attacker impersonate a user, service, workload, or system? |
| Tampering | Can data, code, configuration, or communication be modified without authorization? |
| Repudiation | Can an action occur without sufficient evidence to establish who performed it? |
| Information Disclosure | Can sensitive information be accessed or exposed without authorization? |
| Denial of Service | Can a component or service be disrupted or made unavailable? |
| Elevation of Privilege | Can an attacker obtain permissions beyond those intended? |

### 6.1 Threat Register

| Threat ID | Component / Flow | STRIDE category | Threat scenario | Potential impact |
|---|---|---|---|---|
| T-01 | [Component] | [STRIDE] | [Scenario] | [Impact] |
| T-02 | [Component] | [STRIDE] | [Scenario] | [Impact] |

---

## 7. Detailed Threat Assessment

Repeat this section for each identified threat.

### [Threat ID] - [Threat Title]

**Affected component:** [Component or flow]

**STRIDE category:** [One or more STRIDE categories]

**Threat scenario:**
Describe how the threat could occur, including the attack path and relevant preconditions.

**Threat actor:**
[External attacker / malicious insider / compromised identity / compromised workload / accidental operator error / other]

**Potential impact:**
Describe the effect on confidentiality, integrity, availability, accountability, or business operations.

**Existing controls:**
List only controls supported by architecture documentation or validation evidence.

**Control evidence:**
Reference relevant CLI output, screenshots, configuration, test results, or project documentation.

**Inherent risk:**

- Likelihood: [1–5]
- Impact: [1–5]
- Score: [Likelihood × Impact]
- Rating: [Low / Medium / High / Critical]

**Recommended mitigation:**
Describe the additional controls or actions recommended to reduce the threat.

**Residual risk:**

- Likelihood: [1–5]
- Impact: [1–5]
- Score: [Likelihood × Impact]
- Rating: [Low / Medium / High / Critical]

**Residual risk rationale:**
Explain why the residual likelihood or impact differs from the inherent assessment. If no reduction is justified, retain the original rating.

**Control status:** [Implemented / Validated / Partially validated / Proposed / Unverified / Not applicable]

**Risk owner:** [Role or team]

**Treatment decision:** [Mitigate / Accept / Transfer / Avoid]

---

## 8. Risk Scoring Method

Use Likelihood × Impact, with both values scored from 1 to 5.

### 8.1 Likelihood Scale

| Score | Rating | Description |
|---|---|---|
| 1 | Rare | Highly unlikely under normal operating conditions |
| 2 | Unlikely | Possible but not expected in normal circumstances |
| 3 | Possible | Could occur under realistic conditions |
| 4 | Likely | Expected to occur in some circumstances |
| 5 | Almost Certain | Expected to occur frequently or imminently |

### 8.2 Impact Scale

| Score | Rating | Description |
|---|---|---|
| 1 | Negligible | Minimal impact with little operational consequence |
| 2 | Minor | Limited impact, recoverable with routine effort |
| 3 | Moderate | Noticeable disruption or limited data/security impact |
| 4 | Major | Significant security, operational, or business impact |
| 5 | Severe | Critical compromise, major data exposure, or serious service disruption |

### 8.3 Risk Rating

| Score | Risk rating |
|---|---|
| 1–4 | Low |
| 5–9 | Medium |
| 10–16 | High |
| 17–25 | Critical |

Calculate each score as:

`Risk Score = Likelihood × Impact`

Do not reduce a residual score without explaining which existing or proposed control justifies the reduction. Proposed controls must not be represented as implemented.

---

## 9. Risk Treatment Plan

| Risk ID | Risk description | Treatment | Recommended action | Owner | Target date | Status |
|---|---|---|---|---|---|---|
| T-01 | [Risk] | [Mitigate / Accept / Transfer / Avoid] | [Action] | [Owner] | [Date] | [Status] |
| T-02 | [Risk] | [Treatment] | [Action] | [Owner] | [Date] | [Status] |

### 9.1 Treatment Status

Use consistent status values:

- Implemented
- Validated
- Partially validated
- Proposed
- Unverified
- Not applicable

---

## 10. Residual Risk Assessment

Summarize the risks remaining after considering existing controls and proposed treatment.

| Risk ID | Inherent score | Residual score | Residual rating | Rationale | Acceptance required |
|---|---:|---:|---|---|---|
| T-01 | [Score] | [Score] | [Rating] | [Rationale] | [Yes / No] |
| T-02 | [Score] | [Score] | [Rating] | [Rationale] | [Yes / No] |

Identify risks requiring formal acceptance or additional management attention.

---

## 11. Validation and Evidence

Document how the architecture and existing controls were verified.

| Evidence ID | Control or claim | Validation method | Result | Evidence location |
|---|---|---|---|---|
| E-01 | [Control] | [CLI / Console / Test / Document review] | [Pass / Fail / Not verified] | [Path] |
| E-02 | [Control] | [Method] | [Result] | [Path] |

Evidence should be:

- Relevant to the specific control or claim.
- Traceable to the assessed system.
- Sanitized to remove credentials, secrets, and sensitive account identifiers.
- Dated or associated with a known assessment version.
- Clear about whether a check was successful, unsuccessful, or not performed.

---

## 12. Assessment Conclusion

Summarize:

1. The overall security posture of the assessed system.
2. The most significant inherent risks.
3. The effectiveness and limitations of existing controls.
4. The most important residual risks.
5. The recommended priority actions.
6. Any assumptions or evidence gaps that require further review.

Do not describe the system as fully secure or risk-free.

---

## 13. Review and Maintenance

Review the threat model when:

- Architecture or data flows change.
- New AWS services or integrations are introduced.
- IAM permissions or trust relationships change.
- Network segmentation or security-group rules change.
- Sensitive data handling changes.
- New vulnerabilities or threat intelligence affect the system.
- A security incident reveals a previously unidentified threat.
- A significant control is implemented, removed, or found ineffective.

**Last reviewed:** [YYYY-MM-DD]
**Next review:** [YYYY-MM-DD]
**Reviewer:** [Name or role]
**Review outcome:** [No change / Update required / Reassessment required]