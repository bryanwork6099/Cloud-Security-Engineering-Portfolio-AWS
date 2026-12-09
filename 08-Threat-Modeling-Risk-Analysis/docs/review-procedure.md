# Threat Model Review and Maintenance Procedure

## 1. Purpose

This procedure defines how Project 08 threat models, diagrams, and risk assessments are reviewed and maintained.

## 2. Review triggers

Review the relevant model when any of the following occurs:

- IAM trust relationships or permissions change.
- AWS account boundaries or role-assumption paths change.
- VPC topology, routing, subnet associations, or security groups change.
- Compute, database, or application entry points change.
- Terraform modules or deployment permissions change.
- GitHub Actions workflow permissions or jobs change.
- Build dependencies, artifact handling, or secret-management processes change.
- Logging, monitoring, or incident response capabilities change.
- A security incident or significant vulnerability reveals a previously unidentified threat.
- A material change in business or operational requirements occurs.

## 3. Review workflow

### Step 1 - Confirm architecture

Compare the threat model with the current project architecture and implementation documentation.

Identify new, removed, or modified components, identities, data flows, and trust boundaries.

### Step 2 - Review threats

Reassess relevant STRIDE categories and attack paths.

Confirm that existing threat scenarios remain realistic and identify new scenarios introduced by architectural changes.

### Step 3 - Review controls

For each relevant control:

- Confirm the control is documented.
- Identify available validation evidence.
- Confirm the control still applies to the threat.
- Record limitations and unverified assumptions.
- Update the evidence status where justified.

### Step 4 - Reassess risk

Reevaluate inherent and residual likelihood and impact.

Document changes to scores and the reasons for those changes.

### Step 5 - Review recommendations

Check whether proposed mitigations remain relevant and proportionate.

Do not describe a recommendation as implemented until supporting project evidence exists.

### Step 6 - Update documentation

Update affected:

- Threat models.
- Architecture and data-flow diagrams.
- Attack trees.
- Risk register.
- Risk matrix.
- Threat-control mapping.
- Residual-risk assessment.

### Step 7 - Validate consistency

Check Markdown structure, internal references, Mermaid diagrams, risk calculations, and consistency between the models and the consolidated register.

## 4. Review responsibilities

| Activity | Responsibility |
|---|---|
| Architecture accuracy | Project maintainer |
| Threat identification | Security reviewer |
| Risk scoring | Security reviewer with architecture context |
| Control evidence | Project maintainer |
| Residual-risk acceptance | Appropriate system or risk owner |
| Documentation updates | Project maintainer |
| Final review | Independent reviewer where available |

For a portfolio lab, one person may perform multiple roles. Record that limitation rather than implying independent approval occurred.

## 5. Review record

Each formal review should record:

| Field | Description |
|---|---|
| Review date | Date of assessment |
| Model | IAM, VPC, or CI/CD |
| Reviewer | Person performing the review |
| Architecture version | Relevant project or repository revision |
| Changes reviewed | Components, flows, and controls examined |
| Threat changes | Added, removed, or modified scenarios |
| Risk changes | Changed likelihood, impact, or rating |
| Evidence reviewed | Relevant documentation and validation records |
| Outstanding actions | Proposed mitigations and unresolved questions |

## 6. Completion criteria

A review is complete when:

- [ ] The model reflects the documented architecture.
- [ ] Relevant trust boundaries and data flows are accurate.
- [ ] STRIDE scenarios have been reconsidered.
- [ ] Controls have accurate evidence statuses.
- [ ] Risk scores and rationales are consistent.
- [ ] Residual risks are documented.
- [ ] Recommendations are distinguishable from implemented controls.
- [ ] Diagrams and cross-references are consistent.
- [ ] Changes are reviewed before publication.

## 7. Maintenance principle

Threat modeling is an ongoing engineering activity, not a one-time certification.

The documentation represents the architecture and evidence available at the time of review. It should be updated as the systems and their security controls evolve.