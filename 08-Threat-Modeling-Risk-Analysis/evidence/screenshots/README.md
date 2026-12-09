# Screenshot Evidence - Threat Modeling & Risk Analysis

## 1. Purpose

This directory contains reused visual evidence supporting Project 08 - Threat Modeling & Risk Analysis.

The screenshots originate from the completed implementations of:

- Project 01 - IAM Cross-Account Access
- Project 02 - VPC Infrastructure as Code
- Project 03 - CI/CD Security Pipeline

Project 08 uses these existing screenshots to provide visual context for the 28 threats assessed across the three architectures.

The screenshots complement the CLI evidence. They do not replace command output, configuration inspection, or functional validation.

No screenshots were recaptured solely to duplicate evidence for Project 08.

## 2. Evidence Organization

The existing screenshots are organized by their source project:

```text
evidence/
└── screenshots/
    ├── README.md
    ├── project01/
    │   ├── 01-organization...
    │   ├── 02-target-role-trust-policy.png
    │   ├── 03-target-role-permissions.png
    │   ├── 04-source-assume-role-policy.png
    │   ├── 05-positive-iam...
    │   ├── 06-negative-iam...
    │   └── 07-invalid-external-id-test.png
    ├── project02/
    │   ├── 01-vpc-overview.png
    │   ├── 02-subnet-layout.png
    │   ├── 03-route-tables.png
    │   ├── 04-nat-gateways.png
    │   ├── 05-security-groups.png
    │   ├── 06-network-acls.png
    │   ├── 07-flow-logs.png
    │   ├── 08-s3-gateway-endpoint.png
    │   ├── 09-private-ec2.png
    │   ├── 10-systems-manager.png
    │   ├── 11-rds-database.png
    │   ├── 12-load-balancer.png
    │   ├── 13-target-health.png
    │   ├── 14-application-health.png
    │   └── 15-database-tls-validation.png
    └── project03/
        ├── 01-pytest-unit-tests.png
        ├── 02-gitleaks-precommit.png
        ├── 03-pip-audit.png
        ├── 04-terraform-checkov.png
        └── 05-semgrep-sast.png
```

The three abbreviated Project 01 names above are shown with ellipses only to avoid guessing their complete filenames. The actual copied files retain their original filenames.

### Screenshot inventory

| Source project | Screenshot count |
|---|---:|
| Project 01 - IAM | 7 |
| Project 02 - VPC | 15 |
| Project 03 - CI/CD | 5 |
| **Total** | **27** |

The original screenshot files remain in their source project directories.

## 3. Screenshot Evidence Principles

All reused screenshots should:

- Show genuine output from the relevant AWS Console, terminal, GitHub interface, or documentation.
- Retain enough context to identify the configuration or validation being demonstrated.
- Avoid exposing credentials, passwords, ExternalId values, session tokens, secret values, or other sensitive information.
- Remain readable at their original resolution.
- Match the architecture and threat-model documentation.
- Avoid implying that an unverified control has been implemented.
- Be reviewed before publication.
- Be associated with the relevant threat ID or IDs.

Do not create mock screenshots or alter images in ways that change the meaning of the displayed evidence.

A screenshot is supporting evidence, not proof of continuous security enforcement or complete control effectiveness.

## 4. Project 01 - IAM Cross-Account Access

### 4.1 Available screenshot evidence

The seven existing screenshots cover:

| Screenshot | Evidence objective | Relevant threats |
|---|---|---|
| `01-organization...` | Organization or account context shown in the original screenshot | IAM-01, IAM-05 |
| `02-target-role-trust-policy.png` | Target role trust relationship and ExternalId condition | IAM-02, IAM-03 |
| `03-target-role-permissions.png` | Target role permissions and policy attachment | IAM-04 |
| `04-source-assume-role-policy.png` | Source role-assumption permission | IAM-01, IAM-04 |
| `05-positive-iam...` | Positive IAM authorization validation | IAM-04 |
| `06-negative-iam...` | Negative IAM authorization validation | IAM-04 |
| `07-invalid-external-id-test.png` | Denied AssumeRole attempt using an incorrect ExternalId | IAM-02, IAM-03 |

The abbreviated names in this table are descriptive references, not replacement filenames. Keep the original filenames.

### 4.2 Evidence limitations

- Sanitize account identifiers and complete ARNs before publication.
- Do not expose the ExternalId value.
- Do not expose temporary STS credentials or session tokens.
- Do not claim MFA enforcement unless separately verified.
- Do not imply that operational CloudTrail alerting, retention, or review is configured.
- Do not claim S3 `ListBuckets` validation succeeded; it was not completed.

The screenshots should be interpreted alongside the CLI records for the target trust policy, source policy, target role permissions, and positive and negative authorization tests.

## 5. Project 02 - VPC Infrastructure as Code

### 5.1 Available screenshot evidence

The fifteen existing screenshots cover:

| Screenshot | Evidence objective | Relevant threats |
|---|---|---|
| `01-vpc-overview.png` | VPC architecture overview | VPC-01, VPC-02, VPC-03 |
| `02-subnet-layout.png` | Subnet segmentation | VPC-01, VPC-02, VPC-03 |
| `03-route-tables.png` | Route-table configuration | VPC-02, VPC-03, VPC-06 |
| `04-nat-gateways.png` | NAT Gateway configuration | VPC-06, VPC-11 |
| `05-security-groups.png` | Security-group configuration | VPC-01, VPC-02, VPC-03, VPC-06 |
| `06-network-acls.png` | Network ACL configuration | VPC-06 |
| `07-flow-logs.png` | VPC Flow Logs configuration | VPC-08 |
| `08-s3-gateway-endpoint.png` | S3 Gateway endpoint configuration | VPC-06 |
| `09-private-ec2.png` | Private application instance configuration | VPC-02, VPC-04 |
| `10-systems-manager.png` | Systems Manager access | VPC-05 |
| `11-rds-database.png` | RDS database configuration | VPC-03, VPC-07, VPC-11 |
| `12-load-balancer.png` | Load balancer configuration | VPC-01, VPC-12 |
| `13-target-health.png` | Target-group health | VPC-01, VPC-04 |
| `14-application-health.png` | Application health validation | VPC-01, VPC-04 |
| `15-database-tls-validation.png` | Database TLS validation | VPC-03 |

### 5.2 Evidence limitations

- Do not show database passwords or secret values.
- Do not expose sensitive connection strings.
- Sanitize account and resource identifiers when appropriate.
- Do not show Terraform state contents or saved plan contents.
- Keep the HTTP-only ALB limitation visible in the documentation.
- Do not represent Flow Logs as active threat detection without evidence of alerting and investigation.
- Do not describe Single-AZ RDS as highly available.
- Do not imply that backup restoration or Multi-AZ failover has been tested unless separate evidence supports it.
- The RDS screenshot alone does not establish that every database credential rotation or backup-recovery behavior has been tested.

The HTTP-only ALB configuration is particularly relevant to VPC-12 and its documented residual risk. The screenshot should not be interpreted as evidence that HTTPS is configured.

## 6. Project 03 - CI/CD Security Pipeline

### 6.1 Available screenshot evidence

The five existing screenshots cover:

| Screenshot | Evidence objective | Relevant threats |
|---|---|---|
| `01-pytest-unit-tests.png` | Local unit-test results | CICD-07 |
| `02-gitleaks-precommit.png` | Pre-commit Gitleaks validation | CICD-04, CICD-06 |
| `03-pip-audit.png` | Dependency audit results | CICD-05 |
| `04-terraform-checkov.png` | Terraform and Checkov validation | CICD-07 |
| `05-semgrep-sast.png` | Static analysis results | CICD-05, CICD-07 |

### 6.2 Evidence limitations

The screenshots demonstrate selected local validation results. They do not independently establish:

- Successful hosted GitHub Actions execution.
- Successful hosted Docker image build.
- Successful Trivy scanning.
- Branch protection or required status checks.
- Merge-blocking behavior.
- Runner isolation and hardening.
- Complete security coverage of all dependencies, source code, or third-party actions.

Docker Engine was unavailable during local validation, so the Docker image build and Trivy scan were not run locally.

Do not present workflow configuration or local validation screenshots as proof of successful hosted execution.

## 7. Threat Traceability

The screenshot evidence supports the three architecture-specific threat models:

| Threat model | Threat IDs |
|---|---|
| Project 01 - IAM | IAM-01 through IAM-06 |
| Project 02 - VPC | VPC-01 through VPC-12 |
| Project 03 - CI/CD | CICD-01 through CICD-10 |
| **Total** | **28 threats** |

Not every threat has a dedicated screenshot. Some threats are assessed using a combination of CLI evidence, architecture documentation, configuration context, and explicit validation limitations.

The presence of a screenshot does not automatically mean the corresponding control is fully validated.

## 8. Screenshot Review Checklist

Before publishing the reused screenshots, verify:

- [ ] The screenshot is an original artifact from its source project.
- [ ] The screenshot is stored under the correct Project 08 source-project folder.
- [ ] The filename remains unchanged.
- [ ] Sensitive values are hidden or sanitized.
- [ ] The screenshot is readable.
- [ ] The screenshot matches the documented architecture.
- [ ] The evidence does not overstate control effectiveness.
- [ ] Relevant threat IDs are documented.
- [ ] Corresponding CLI evidence is included where available.
- [ ] The screenshot is reviewed before publication.

This checklist is a publication review requirement; it does not imply that new screenshots need to be captured.

## 9. Evidence Traceability

The screenshots provide visual context for:

| Documentation | Evidence relationship |
|---|---|
| `models/iam-threat-model.md` | Supports IAM threat and control assessments |
| `models/vpc-threat-model.md` | Supports VPC threat and control assessments |
| `models/cicd-threat-model.md` | Supports CI/CD threat and control assessments |
| `diagrams/architecture-overview.md` | Provides consolidated architecture context |
| `diagrams/vpc-data-flow.md` | Provides VPC traffic-flow context |
| `diagrams/cicd-data-flow.md` | Provides CI/CD data-flow context |
| `diagrams/iam-trust-boundaries.md` | Provides cross-account IAM trust context |
| `risk-assessment/risk-register.md` | Supports consolidated risk identification |
| `risk-assessment/threat-control-mapping.md` | Supports control-status and validation references |
| `risk-assessment/residual-risk-assessment.md` | Supports remaining-risk analysis |

The evidence must maintain the same threat ID-to-scenario associations used by the individual threat models and risk documents.

## 10. Evidence Limitations

Screenshots are point-in-time records. They do not independently establish:

- Continuous enforcement of a security control.
- Complete coverage of all resources.
- Successful testing beyond the displayed result.
- Operational monitoring or incident response.
- Future configuration integrity.
- Successful hosted pipeline execution when only local results or workflow configuration are displayed.
- Successful recovery or failover when only backup configuration is displayed.

Where available, pair screenshots with the corresponding CLI evidence and document the validation scope.

If evidence is unavailable, document the limitation rather than substituting an illustrative screenshot.

## 11. Conclusion

The 27 reused screenshots provide visual context for the architecture and selected security controls assessed in Project 08.

They complement the existing CLI evidence and help reviewers understand the technical basis of the 28 threat scenarios across Projects 01, 02, and 03.

Together, the CLI and screenshot evidence support the Project 08 threat models, risk register, threat-control mapping, and residual-risk assessment while preserving the limitations of the original evidence.