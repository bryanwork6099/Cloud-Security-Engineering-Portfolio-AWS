# Threat Risk Matrix

## 1. Purpose

This document defines the risk matrix used by Project 08 - Threat Modeling & Risk Analysis.

It provides a consistent method for evaluating the likelihood and impact of identified threats across:

- Project 01 - IAM Cross-Account Access
- Project 02 - VPC Infrastructure as Code
- Project 03 - CI/CD Security Pipeline

The matrix supports risk prioritization and treatment decisions. It does not replace the detailed scoring rationale in each architecture-specific threat model.

## 2. Risk Calculation

Risk is calculated using:

**Risk Score = Likelihood × Impact**

Both dimensions use a scale from 1 to 5.

The resulting score ranges from 1 to 25.

## 3. Likelihood Scale

| Score | Rating | Description |
|---:|---|---|
| 1 | Rare | Requires exceptional circumstances or multiple unlikely conditions |
| 2 | Unlikely | Possible, but not expected under normal operating conditions |
| 3 | Possible | A credible scenario that could occur under certain conditions |
| 4 | Likely | Conditions make the scenario reasonably expected without additional controls |
| 5 | Almost Certain | Expected to occur frequently or under readily available conditions |

Likelihood should consider the threat scenario, exposure, attacker opportunity, existing controls, and available evidence.

## 4. Impact Scale

| Score | Rating | Description |
|---:|---|---|
| 1 | Negligible | Minimal operational or security consequence |
| 2 | Minor | Limited impact with straightforward recovery |
| 3 | Moderate | Noticeable service, data, or security impact requiring corrective action |
| 4 | Major | Significant data exposure, service disruption, or security compromise |
| 5 | Severe | Extensive compromise, critical data loss, or major business impact |

Impact should consider confidentiality, integrity, availability, operational disruption, and potential recovery effort.

## 5. Risk Classification

| Risk score | Classification | General response |
|---:|---|---|
| 1–4 | Low | Maintain existing controls and review periodically |
| 5–9 | Medium | Plan proportionate mitigation and monitor |
| 10–16 | High | Prioritize mitigation and track treatment |
| 17–25 | Critical | Require urgent risk treatment and documented acceptance if unresolved |

The classification is based on the numerical score, not personal judgment alone.

## 6. Risk Matrix

Each cell represents Likelihood × Impact.

| Likelihood ↓ / Impact → | 1 Negligible | 2 Minor | 3 Moderate | 4 Major | 5 Severe |
|---|---:|---:|---:|---:|---:|
| **5 Almost Certain** | 5 Medium | 10 High | 15 High | 20 Critical | 25 Critical |
| **4 Likely** | 4 Low | 8 Medium | 12 High | 16 High | 20 Critical |
| **3 Possible** | 3 Low | 6 Medium | 9 Medium | 12 High | 15 High |
| **2 Unlikely** | 2 Low | 4 Low | 6 Medium | 8 Medium | 10 High |
| **1 Rare** | 1 Low | 2 Low | 3 Low | 4 Low | 5 Medium |

## 7. Inherent and Residual Risk

Two risk scores are recorded for each threat.

### Inherent Risk

Inherent risk represents the estimated risk before considering the effectiveness of the documented security controls.

It describes the potential exposure associated with the threat scenario.

### Residual Risk

Residual risk represents the estimated risk after considering applicable existing controls and their documented validation status.

Residual risk must not assume that proposed or unverified controls are already effective.

For example:

- A configured and validated control may support a lower residual likelihood or impact.
- A partially validated control should be assessed conservatively.
- A proposed control must not be credited as an implemented mitigation.
- An unverified control must not be treated as proven effective.

## 8. Scoring Guidelines

Use the following process when scoring a threat:

1. Define the threat scenario and affected asset.
2. Identify the attack conditions and relevant exposure.
3. Determine the inherent likelihood.
4. Determine the inherent impact.
5. Calculate the inherent risk score.
6. Identify existing controls supported by evidence.
7. Evaluate the effectiveness and limitations of those controls.
8. Determine residual likelihood and impact.
9. Calculate the residual risk score.
10. Document the scoring rationale and recommended treatment.

A score should be explainable and repeatable by another reviewer using the same evidence.

## 9. Risk Treatment Priority

| Risk level | Expected treatment |
|---|---|
| Low | Maintain controls and include in routine reviews |
| Medium | Identify proportionate improvements and monitor |
| High | Prioritize corrective action and assign an owner |
| Critical | Escalate for urgent treatment and document any acceptance decision |

Risk acceptance should identify the responsible decision-maker, justification, review date, and any compensating controls.

## 10. Scoring Limitations

Risk scoring is a structured prioritization technique, not a precise prediction of attack probability or business loss.

The following limitations apply:

- Scores are qualitative estimates informed by available evidence.
- A numerical score does not guarantee that a threat will or will not occur.
- Similar scores may represent very different threat scenarios.
- The same threat may need reassessment when architecture or exposure changes.
- A control's existence does not automatically prove its effectiveness.
- A low residual score does not eliminate the need for monitoring.

DREAD-inspired questions may be used as qualitative prompts during discussion, but they do not create a second numerical scoring method in this assessment.

## 11. Cross-Project Application

The same scoring scale applies to all three architecture models.

| Project | Assessment focus |
|---|---|
| Project 01 - IAM Cross-Account Access | Identity compromise, trust-policy integrity, excessive permissions, and auditability |
| Project 02 - VPC Infrastructure as Code | Network exposure, workload compromise, data protection, and infrastructure integrity |
| Project 03 - CI/CD Security Pipeline | Repository integrity, workflow permissions, dependency trust, and validation enforcement |

Project-specific scores and their rationale are recorded in:

- `models/iam-threat-model.md`
- `models/vpc-threat-model.md`
- `models/cicd-threat-model.md`

## 12. Conclusion

This risk matrix provides a consistent Likelihood × Impact methodology for evaluating and prioritizing threats across the portfolio's three architecture models.

Using the same scale, explicit scoring rationale, and evidence-based residual-risk assessment helps maintain consistency and makes future reviews easier to reproduce.