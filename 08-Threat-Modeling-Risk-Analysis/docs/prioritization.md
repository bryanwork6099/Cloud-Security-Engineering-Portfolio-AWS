# Risk Scoring and Prioritization

## 1. Purpose

This document defines the consistent risk scoring method used by all Project 08 threat models.

The method uses Likelihood multiplied by Impact.

`Risk Score = Likelihood x Impact`

Both values use a scale from 1 to 5.

## 2. Likelihood scale

| Rating | Label | Guidance |
|---|---|---|
| 1 | Rare | Requires exceptional conditions or multiple independent failures |
| 2 | Unlikely | Possible, but requires significant access, capability, or opportunity |
| 3 | Possible | A credible scenario with identifiable attack paths or weaknesses |
| 4 | Likely | Exposure or weakness makes the scenario relatively straightforward under plausible conditions |
| 5 | Almost Certain | Expected to occur repeatedly or readily exploitable in the assessed operating context |

Likelihood considers:

- Internet or external exposure.
- Required attacker access and capability.
- Complexity and prerequisites.
- Existing preventive controls.
- Known configuration or operational weaknesses.
- Dependency on human actions or third parties.

## 3. Impact scale

| Rating | Label | Guidance |
|---|---|---|
| 1 | Negligible | Minimal disruption or limited non-sensitive information exposure |
| 2 | Minor | Localized impact with straightforward recovery |
| 3 | Moderate | Meaningful service disruption, limited data exposure, or recoverable unauthorized change |
| 4 | Major | Significant compromise, sensitive data exposure, or substantial service disruption |
| 5 | Severe | Broad account or environment compromise, major data loss, or prolonged critical service impact |

Impact considers:

- Confidentiality.
- Integrity.
- Availability.
- Privilege and account scope.
- Number and sensitivity of affected resources.
- Recovery complexity.
- Potential operational and business consequences.

## 4. Risk rating bands

| Score | Rating | Treatment |
|---|---|---|
| 1-4 | Low | Accept with documented rationale or address through routine improvement |
| 5-9 | Medium | Plan proportionate mitigation and review periodically |
| 10-16 | High | Prioritize mitigation and define accountable ownership |
| 17-25 | Critical | Immediate management attention and mitigation planning required |

## 5. Risk matrix

| Likelihood / Impact | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|
| 5 - Almost Certain | 5 Medium | 10 High | 15 High | 20 Critical | 25 Critical |
| 4 - Likely | 4 Low | 8 Medium | 12 High | 16 High | 20 Critical |
| 3 - Possible | 3 Low | 6 Medium | 9 Medium | 12 High | 15 High |
| 2 - Unlikely | 2 Low | 4 Low | 6 Medium | 8 Medium | 10 High |
| 1 - Rare | 1 Low | 2 Low | 3 Low | 4 Low | 5 Medium |

## 6. Inherent and residual risk

Inherent risk describes the risk before considering the documented mitigating controls.

Residual risk describes the remaining risk after considering relevant controls.

For each assessment:

1. Record the plausible scenario and inherent likelihood and impact.
2. Identify existing controls and their evidence status.
3. Determine whether the controls reduce likelihood, impact, or both.
4. Record residual likelihood and impact with a written rationale.
5. Calculate the residual score.
6. Identify additional mitigations where residual risk remains unacceptable.

Do not lower a score solely because a control exists on paper. Consider whether it is relevant, implemented, and validated.

If control effectiveness is unverified, state that limitation and avoid assuming the control fully reduces risk.

## 7. Prioritization principles

Prioritize risks using:

- Potential impact on confidentiality, integrity, and availability.
- Exposure of the affected component.
- Ease and prerequisites of exploitation.
- Privilege or account scope obtainable by an attacker.
- Sensitivity of affected information.
- Effectiveness and validation status of existing controls.
- Ability to detect and recover from the scenario.

A lower-scored threat may still require attention when it affects a critical trust boundary or creates a dependency for multiple attack paths.

## 8. Scoring limitations

Scores are qualitative estimates, not actuarial predictions or measured probabilities.

They are intended to support consistent comparison and prioritization within this portfolio.

Scores should be revisited when architecture, threat intelligence, validation results, or operating conditions change.

## 9. DREAD-inspired discussion

Questions about damage, reproducibility, exploitability, affected users, and discoverability may be used to challenge assumptions during review.

They are qualitative discussion prompts only. They do not create a second numerical scoring system and do not replace the Likelihood x Impact method.