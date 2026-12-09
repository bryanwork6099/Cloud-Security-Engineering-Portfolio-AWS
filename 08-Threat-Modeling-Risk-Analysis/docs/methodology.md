# Threat Modeling and Risk Assessment Methodology

## 1. Purpose

This methodology defines a repeatable approach for identifying, analyzing, prioritizing, and tracking security threats across the AWS Cloud Security Engineering Portfolio.

The assessment focuses on three implemented portfolio systems:

1. Project 01 - IAM Cross-Account Access
2. Project 02 - VPC Infrastructure as Code
3. Project 03 - CI/CD Security Pipeline

The objective is to evaluate the security properties of the documented architectures, identify realistic attack paths, assess existing controls, and identify residual risks and recommended improvements.

This is an architecture-specific security assessment. It does not claim that every identified threat has been tested through penetration testing or that every recommended control has been deployed.

## 2. Assessment questions

The assessment follows four fundamental questions.

### 2.1 What are we building?

Establish the system boundaries, components, identities, data flows, trust relationships, external dependencies, and security assumptions.

### 2.2 What can go wrong?

Identify threats to confidentiality, integrity, availability, accountability, and authorization.

Use STRIDE to systematically examine the architecture and its trust boundaries.

### 2.3 What should we do about it?

Identify preventive, detective, and corrective controls.

Map existing controls to threats, identify control gaps, and recommend proportionate mitigations.

### 2.4 Did we do a good job?

Review whether:

- Important system components and trust boundaries are represented.
- Threats are specific to the documented architecture.
- Existing controls are supported by project documentation or validation evidence.
- Risk scores use a consistent methodology.
- Residual risks are explicitly recorded.
- Recommendations have clear security objectives.
- Documentation and diagrams agree with the underlying project architecture.

## 3. Scope

### In scope

| Project | Assessment focus |
|---|---|
| Project 01 | Cross-account IAM role assumption, trust policy, ExternalId, permissions, temporary credentials |
| Project 02 | VPC segmentation, routing, security groups, NACLs, EC2, RDS, ALB, administration, logging, Terraform |
| Project 03 | GitHub Actions workflow, repository permissions, dependency security, secret scanning, SAST, IaC scanning, container scanning |

### Supporting context

Projects 04 through 07 may be referenced when their documented security capabilities are relevant to a threat or control.

They are not redeployed or reimplemented as part of this assessment.

Project 11 - Web Application Security remains a separate portfolio project and is not part of the three primary Project 08 assessment models.

### Out of scope

- Production penetration testing.
- Unapproved exploitation of AWS resources.
- Modification of deployed infrastructure.
- Deployment of proposed mitigations.
- Claims about controls that have not been verified.
- A comprehensive assessment of every AWS service or portfolio project.

## 4. System characterization

For each architecture, document:

- Business and technical purpose.
- Components and dependencies.
- Entry points and exposed services.
- Identities and authorization relationships.
- Sensitive data and credentials.
- Network and logical trust boundaries.
- Administrative interfaces.
- Logging and monitoring capabilities.
- External services and third-party dependencies.

Architecture diagrams must represent documented behavior rather than assumed functionality.

## 5. Threat identification

Use STRIDE to examine each relevant component, data flow, identity, and trust boundary.

Threat scenarios should identify:

1. Threat actor or initiating condition.
2. Target component or trust boundary.
3. Attack technique or failure condition.
4. Security property affected.
5. Potential business or technical consequence.
6. Existing mitigating controls.
7. Remaining exposure.

A threat should describe a plausible security scenario, not merely name a generic vulnerability.

## 6. Risk assessment

Each threat receives two ratings:

- Likelihood: 1 to 5.
- Impact: 1 to 5.

Risk score:

`Risk Score = Likelihood x Impact`

| Score | Rating |
|---|---|
| 1-4 | Low |
| 5-9 | Medium |
| 10-16 | High |
| 17-25 | Critical |

The rating definitions and prioritization guidance are documented in `prioritization.md`.

Risk scores are qualitative engineering estimates based on the documented architecture, exposure, existing controls, and plausible consequences. They are not measured incident probabilities.

## 7. Control assessment

Controls are categorized by function:

- Preventive: reduce the likelihood of a threat succeeding.
- Detective: identify suspicious activity or control failure.
- Corrective: support recovery, containment, or restoration.

Record the evidence status of each control:

| Status | Meaning |
|---|---|
| Implemented | Existing project documentation describes the control as implemented |
| Validated | Available project evidence records a successful validation |
| Partially validated | Some aspects were tested, but full effectiveness is not established |
| Proposed | Recommended but not claimed as deployed |
| Unverified | Available evidence is insufficient to establish implementation or effectiveness |
| Not applicable | The control does not apply to the assessed scenario |

A documented control is not automatically proof of operational effectiveness.

## 8. Residual risk

Residual risk is the exposure remaining after considering the documented controls.

For each significant threat, assess:

- Whether the control reduces likelihood, impact, or both.
- Whether the control has been validated.
- Whether operational dependencies remain.
- Whether the threat can bypass the control.
- Whether further mitigation is proportionate.

Do not automatically reduce a risk score merely because a control is listed. The rationale for any adjusted rating must be documented.

## 9. Assessment outputs

The assessment produces:

- Three architecture-specific threat models.
- Architecture and trust-boundary diagrams.
- STRIDE threat analysis.
- Attack-tree scenarios.
- Consolidated risk register.
- Risk matrix.
- Threat-to-control mapping.
- Residual-risk assessment.
- Reusable threat-model template.
- Review and maintenance procedure.
- Documentation and CLI validation evidence.

## 10. Assumptions and limitations

This assessment uses the project documentation and validation information available in the portfolio repository.

It does not independently establish the current state of every AWS resource, GitHub repository setting, third-party service, or operational process.

Where documentation does not establish a control's effectiveness, the assessment records that limitation rather than assuming success.

Risk ratings may change when architecture, exposure, threat intelligence, validation results, or operational requirements change.

## 11. References

- STRIDE threat modeling methodology.
- Microsoft Security Development Lifecycle threat modeling concepts.
- OWASP Threat Modeling guidance.
- AWS Well-Architected Framework - Security Pillar.
- AWS IAM security best practices.