# Project 08 - Threat Modeling & Risk Analysis

## 1. Project Overview

This project applies structured threat modeling and risk assessment to three AWS cloud security architectures developed as part of the AWS Cloud Security Engineering Portfolio.

The assessment identifies potential threats, evaluates security boundaries, maps existing controls, and prioritizes residual risks.

The project focuses on:

1. Project 01 - IAM Cross-Account Access
2. Project 02 - VPC Infrastructure as Code
3. Project 03 - CI/CD Security Pipeline

The assessment uses STRIDE threat classification and a Likelihood × Impact risk-scoring methodology.

The objective is to demonstrate practical cloud security architecture analysis, risk prioritization, security-control traceability, and defensible technical documentation.

## 2. Objectives

- Identify assets, trust boundaries, and data flows.
- Analyze potential threats using STRIDE.
- Build architecture-specific threat models.
- Develop attack trees for representative attack scenarios.
- Evaluate inherent and residual risk.
- Map threats to existing and recommended security controls.
- Identify control limitations and unverified security assumptions.
- Establish a repeatable threat-modeling methodology.
- Maintain evidence supporting architecture and control assessments.

## 3. Assessment Scope

### In Scope

| Project | Architecture | Assessment focus |
|---|---|---|
| Project 01 | IAM Cross-Account Access | Identity trust, role assumption, permissions, and auditability |
| Project 02 | VPC Infrastructure as Code | Network segmentation, workload security, database protection, and infrastructure integrity |
| Project 03 | CI/CD Security Pipeline | Repository integrity, workflow permissions, dependency security, and automated validation |

Projects 04–07 provide supporting security context where relevant. Their architectures are not independently rebuilt or reimplemented by this project.

Project 11 - Web Application Security is maintained separately and is outside this assessment's scope.

### Out of Scope

- Deploying new AWS infrastructure.
- Performing unauthorized penetration testing.
- Claiming exploitation of hypothetical attack paths.
- Treating proposed controls as implemented.
- Assessing architectures not included in the defined scope.

## 4. Methodology

The assessment follows four fundamental questions:

1. What are we building?
2. What can go wrong?
3. What should we do about it?
4. Did we do a good job?

### STRIDE Threat Classification

| Category | Meaning |
|---|---|
| Spoofing | Impersonating an identity or system |
| Tampering | Unauthorized modification of data or configuration |
| Repudiation | Denying an action because accountability or evidence is insufficient |
| Information Disclosure | Unauthorized exposure of sensitive information |
| Denial of Service | Disrupting availability or access to services |
| Elevation of Privilege | Obtaining permissions beyond intended authorization |

### Risk Scoring

Risk is calculated using:

**Risk Score = Likelihood × Impact**

Both dimensions use a 1–5 scale.

| Score | Risk classification |
|---:|---|
| 1–4 | Low |
| 5–9 | Medium |
| 10–16 | High |
| 17–25 | Critical |

Inherent risk represents the estimated exposure before considering existing controls.

Residual risk represents the estimated exposure after considering documented controls and their supported validation status.

DREAD-inspired questions may support qualitative discussion, but do not introduce a separate numerical scoring method.

Refer to `docs/methodology.md`, `docs/stride-reference.md`, and `risk-assessment/risk-matrix.md` for the detailed methodology.

## 5. Architecture Overview

The three assessed architectures are independent projects. The consolidated diagram represents the assessment scope and security boundaries, not a deployed integration between them.

```mermaid id="overview08"
flowchart TB
    subgraph P01["Project 01 - IAM Cross-Account Access"]
        IAMUSER["Source IAM Identity"]
        IAMSTS["AWS STS AssumeRole"]
        IAMROLE["Target Audit Role"]
        IAMUSER --> IAMSTS --> IAMROLE
    end

    subgraph P02["Project 02 - VPC Infrastructure as Code"]
        ALB["Public Application Load Balancer"]
        APP["Private EC2 Application Tier"]
        DB["Private RDS PostgreSQL"]
        ALB --> APP --> DB
    end

    subgraph P03["Project 03 - CI/CD Security Pipeline"]
        REPO["GitHub Repository"]
        WORKFLOW["GitHub Actions"]
        SCANS["Automated Security Checks"]
        REPO --> WORKFLOW --> SCANS
    end

    IAMROLE -. "Independent architecture" .- P02
    P02 -. "Independent architecture" .- P03
```

Detailed architecture and trust-boundary diagrams are available in the `diagrams/` directory.

## 6. Threat Models

| Threat model | Description |
|---|---|
| `models/iam-threat-model.md` | Cross-account IAM trust and authorization threats |
| `models/vpc-threat-model.md` | VPC network, workload, and database threats |
| `models/cicd-threat-model.md` | CI/CD pipeline integrity and execution threats |
| `models/threat-model-template.md` | Reusable architecture threat-modeling template |

Each model documents:

- Architecture and assets.
- Trust boundaries and data flows.
- STRIDE threat scenarios.
- Inherent and residual risk scores.
- Existing security controls.
- Recommended mitigations.
- Validation evidence and limitations.

## 7. Architecture Diagrams

| Diagram | Description |
|---|---|
| `diagrams/architecture-overview.md` | Consolidated assessment scope and architecture relationships |
| `diagrams/vpc-data-flow.md` | VPC network flows and security boundaries |
| `diagrams/cicd-data-flow.md` | CI/CD workflow stages and trust boundaries |
| `diagrams/iam-trust-boundaries.md` | Cross-account IAM authorization and trust boundaries |

## 8. Attack Trees

Three attack trees explore representative attack objectives.

| Attack tree | Objective |
|---|---|
| `diagrams/attack-trees/data-exfiltration.md` | Examine potential paths to unauthorized data exfiltration |
| `diagrams/attack-trees/pipeline-compromise.md` | Examine potential paths to CI/CD pipeline compromise |
| `diagrams/attack-trees/privilege-escalation.md` | Examine potential paths to unauthorized privilege escalation |

These are analytical threat scenarios. They do not represent confirmed incidents or completed penetration tests.

## 9. Risk Assessment

| Document | Purpose |
|---|---|
| `risk-assessment/risk-register.md` | Consolidated inventory of identified threats |
| `risk-assessment/risk-matrix.md` | Likelihood × Impact scoring methodology |
| `risk-assessment/threat-control-mapping.md` | Traceability between threats, controls, and evidence |
| `risk-assessment/residual-risk-assessment.md` | Remaining risks and recommended treatment |

### Key Risk Findings

**Project 01 - IAM Cross-Account Access**

The architecture uses restricted role-assumption permissions, a target trust policy, an ExternalId condition, and a dedicated read-only role policy.

Remaining concerns include source identity compromise, trust-policy integrity, permission changes, and operational auditability.

**Project 02 - VPC Infrastructure as Code**

The architecture uses public, private application, and isolated database subnets, security-group segmentation, private EC2 instances, private RDS, Secrets Manager, and VPC Flow Logs.

A significant residual concern is the HTTP-only ALB listener, which does not provide HTTPS protection for client-to-ALB traffic.

**Project 03 - CI/CD Security Pipeline**

The workflow includes automated testing, static analysis, secret scanning, dependency auditing, infrastructure scanning, and configured container scanning.

Remaining concerns include unverified branch protection, required status checks, hosted workflow execution, and hosted Trivy validation.

## 10. Security Controls and Validation

### Project 01

Documented validation includes:

- Correct ExternalId role assumption succeeded.
- Incorrect ExternalId role assumption was denied.
- Assumed-role identity was verified.
- IAM inspection operations succeeded.
- `iam:CreateRole` was denied.
- One attached managed policy and no inline policies were confirmed.

S3 `ListBuckets` was not verified because the account was not signed up for S3.

### Project 02

Documented validation includes:

- Terraform formatting and validation.
- VPC, subnet, route, security-group, and network ACL inspection.
- EC2 instances without public IPv4 addresses.
- SSM managed-instance status.
- Application health endpoint validation.
- RDS availability, encryption, and private-access configuration.
- Secrets Manager integration and credential rotation configuration.
- PostgreSQL TLS 1.3 with hostname verification.
- Flow Logs and S3 Gateway endpoint configuration.

### Project 03

Documented local validation includes:

- Three pytest tests passed.
- Synthetic secret detection by Gitleaks.
- Synthetic vulnerabilities detected by Semgrep.
- `pip-audit` reported no known vulnerabilities.
- Checkov reported 63 passed, 0 failed, 9 skipped, and 0 parse errors across 15 resources.
- Workflow YAML and static structure validation passed.

Hosted GitHub Actions execution, hosted Trivy scanning, branch protection, and merge-blocking behavior are not established by the available evidence.

## 11. Residual Risk and Limitations

The assessment identifies remaining exposure rather than assuming that all risks have been eliminated.

Important limitations include:

- Project 01 does not establish MFA configuration or operational CloudTrail alerting and retention.
- Project 02 uses an HTTP-only ALB listener.
- Project 02 uses Single-AZ RDS.
- Project 02 Flow Logs do not independently establish active threat detection.
- Project 03 hosted workflow execution and successful hosted Trivy scanning are not established.
- Project 03 branch protection and required status checks remain unverified.

Recommended mitigations remain recommendations until implementation and validation evidence exists.

## 12. Evidence

Evidence is organized into:

```text
evidence/
├── cli/
│   └── README.md
└── screenshots/
    └── README.md
```

CLI evidence supports configuration inspection and validation. Screenshots provide visual confirmation of selected configurations and results.

All published evidence must be reviewed and sanitized to avoid exposing credentials, secrets, sensitive identifiers, or private configuration.

## 13. Repository Structure

```text
08-Threat-Modeling-Risk-Analysis/
├── README.md
├── models/
│   ├── iam-threat-model.md
│   ├── vpc-threat-model.md
│   ├── cicd-threat-model.md
│   └── threat-model-template.md
├── diagrams/
│   ├── architecture-overview.md
│   ├── vpc-data-flow.md
│   ├── cicd-data-flow.md
│   ├── iam-trust-boundaries.md
│   └── attack-trees/
│       ├── data-exfiltration.md
│       ├── pipeline-compromise.md
│       └── privilege-escalation.md
├── risk-assessment/
│   ├── risk-register.md
│   ├── risk-matrix.md
│   ├── threat-control-mapping.md
│   └── residual-risk-assessment.md
├── docs/
│   ├── methodology.md
│   ├── stride-reference.md
│   ├── prioritization.md
│   └── review-procedure.md
└── evidence/
    ├── cli/
    │   └── README.md
    └── screenshots/
        └── README.md
```

## 14. Review and Maintenance

Threat models and risk assessments should be reviewed when:

- Architecture or data flows change.
- IAM permissions or trust relationships change.
- Network exposure or security-group rules change.
- Workload or database access changes.
- CI/CD workflow permissions, triggers, or dependencies change.
- New security findings or validation evidence become available.
- A security incident reveals a previously unidentified threat.

The review process is documented in `docs/review-procedure.md`.

## 15. Conclusion

Project 08 demonstrates a structured approach to threat modeling and risk analysis across identity security, network infrastructure, and CI/CD automation.

By applying STRIDE, consistent Likelihood × Impact scoring, attack-tree analysis, control mapping, and residual-risk assessment, the project provides a repeatable method for identifying and prioritizing cloud security risks.

The resulting documentation connects architecture design with security validation and clearly distinguishes existing protections from proposed improvements and unverified assumptions.