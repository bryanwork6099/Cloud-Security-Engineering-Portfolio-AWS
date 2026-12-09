# CLI Evidence - Threat Modeling & Risk Analysis

## 1. Purpose

This directory contains reused command-line evidence supporting Project 08 - Threat Modeling & Risk Analysis.

The evidence originates from the completed implementations of:

- Project 01 - IAM Cross-Account Access
- Project 02 - VPC Infrastructure as Code
- Project 03 - CI/CD Security Pipeline

Project 08 analyzes these existing architectures. It does not deploy additional AWS infrastructure or repeat inspections and validation tests solely to duplicate evidence.

The evidence connects the 28 documented threat scenarios to existing architecture, security configurations, and available validation results.

## 2. Evidence Sources and Organization

The evidence is organized by its original project:

```text
evidence/
└── cli/
    ├── README.md
    ├── project01/
    │   ├── 00-active-identity.json
    │   ├── 01-target-role-trust-policy-SANITIZED.json
    │   ├── 02-target-read-only-permissions.json
    │   ├── 03-target-role-attached-policies.json
    │   ├── 04-target-role-inline-policies.json
    │   ├── 05-positive-iam-read-test.txt
    │   ├── 06-source-identity.json
    │   ├── 07-source-assume-role-policy.json
    │   ├── 08-invalid-external-id-test.txt
    │   ├── 09-iam-create-role-denied.txt
    │   ├── project01-source-assume-role-policy.txt
    │   ├── project01-source-identity.txt
    │   └── project01-source-policy-inventory.txt
    ├── project02/
    │   └── aws-infrastructure-evidence.txt
    └── project03/
        ├── checkov-final.json
        ├── checkov-infrastructure-scan.log
        ├── gitleaks-clean-scan.log
        ├── pip-audit-development.log
        ├── pip-audit-production.log
        ├── pre-commit-gitleaks-scan.log
        ├── pytest-unit-tests.log
        ├── semgrep-sast-scan.log
        ├── terraform-configuration-validation.log
        ├── validation-summary.json
        └── validation-transcript.txt
```

Project 01 contains the original IAM evidence and three supplementary source identity and policy inventory records. The supplementary records were collected on 2026-12-09 and are not replacements for the original AssumeRole validation evidence.

Project 02 reuses its consolidated infrastructure evidence file.

Project 03 reuses the validation run dated 2026-12-04, timestamped `141551`. Earlier timestamped runs remain in the original Project 03 evidence directory and were not duplicated here.

The original evidence files in Projects 01–03 remain unchanged.

## 3. Evidence Principles

The evidence is interpreted according to these principles:

- Preserve the original command output and validation records.
- Do not modify evidence in a way that changes its meaning.
- Sanitize account identifiers and sensitive values before publication.
- Never publish AWS credentials, session tokens, passwords, secret values, ExternalId values, private keys, or Terraform state contents.
- Distinguish configuration inspection from functional validation.
- Do not claim a test passed unless the existing output supports that conclusion.
- Preserve failed, incomplete, and unavailable validation results as limitations.
- Associate evidence with the relevant threat IDs.
- Do not repeat AWS inspections, validation tests, or screenshot capture merely to duplicate existing evidence.
- Do not fabricate command output or screenshots.

### Evidence status terminology

| Status | Meaning |
|---|---|
| Implemented | The control is present in the documented architecture or configuration |
| Validated | Available evidence confirms the stated behavior |
| Partially validated | Some aspects were validated, but coverage is incomplete |
| Proposed | Recommended treatment that is not established as implemented |
| Unverified | Available evidence does not establish the control or behavior |
| Not applicable | The evidence does not apply to the assessed architecture |

## 4. Project 01 - IAM Cross-Account Access

### 4.1 Available evidence

The reused Project 01 evidence includes:

| Existing evidence | Description | Relevant threats |
|---|---|---|
| `00-active-identity.json` | Sanitized active AWS identity | IAM-01, IAM-05 |
| `01-target-role-trust-policy-SANITIZED.json` | Sanitized target role trust policy | IAM-02, IAM-03 |
| `02-target-read-only-permissions.json` | Target role permission document | IAM-04 |
| `03-target-role-attached-policies.json` | Target role attached managed policies | IAM-04 |
| `04-target-role-inline-policies.json` | Target role inline policy inventory | IAM-04 |
| `05-positive-iam-read-test.txt` | Successful read-only authorization test | IAM-04 |
| `06-source-identity.json` | Source IAM identity | IAM-01 |
| `07-source-assume-role-policy.json` | Source role-assumption policy | IAM-01, IAM-04 |
| `08-invalid-external-id-test.txt` | Denied AssumeRole attempt using an incorrect ExternalId | IAM-02, IAM-03 |
| `09-iam-create-role-denied.txt` | Denied IAM write operation | IAM-04 |
| `project01-source-assume-role-policy.txt` | Supplementary sanitized source policy record | IAM-01, IAM-04 |
| `project01-source-identity.txt` | Supplementary sanitized source identity record | IAM-01 |
| `project01-source-policy-inventory.txt` | Supplementary source managed and inline policy inventory | IAM-01, IAM-04 |

### 4.2 Findings supported by the evidence

The documented Project 01 validation established:

- AssumeRole succeeded with the correct ExternalId.
- The resulting assumed identity was verified.
- `iam:ListRoles` was allowed.
- `iam:CreateRole` was denied.
- AssumeRole with an incorrect ExternalId was denied.
- The target role had one attached managed policy and no inline policies.
- The target trust policy identifies the intended source principal and requires the expected ExternalId condition.

The target role uses the dedicated `Project01-IAMReadOnlyAuditPolicy`. The source AssumeRole policy permits `sts:AssumeRole` on the intended target role. ExternalId enforcement is a target trust-policy condition, not a condition in the source identity policy.

### 4.3 Limitations

The following limitations remain:

- S3 `ListBuckets` validation was not completed because the account was not signed up for S3.
- MFA enforcement was not established.
- Operational CloudTrail alerting, retention, and review were not established.
- ExternalId is an additional trust condition; it is not a substitute for strong authentication or a secret credential.
- Source identity and policy inventory do not independently prove that credentials are protected against compromise.

Do not present these controls as validated.

## 5. Project 02 - VPC Infrastructure as Code

### 5.1 Available evidence

The reused Project 02 CLI evidence is:

`project02/aws-infrastructure-evidence.txt`

It contains consolidated infrastructure inspection output covering:

- VPC and subnet configuration.
- Route tables.
- Security groups and network ACLs.
- VPC Flow Logs configuration and destinations.
- S3 Gateway endpoint.
- Private EC2 instances and IMDSv2 settings.
- Systems Manager instance status.
- RDS configuration.
- ALB configuration and listener.
- Target health.

The corresponding screenshots are retained under `evidence/screenshots/project02/`.

### 5.2 Threat traceability

| Threat ID | Evidence relationship |
|---|---|
| VPC-01 | ALB configuration, public entry point, and security-group rules |
| VPC-02 | Private subnet placement, EC2 addressing, and security groups |
| VPC-03 | RDS configuration, database exposure, and database security-group rules |
| VPC-04 | EC2 configuration, IMDSv2 settings, and network boundaries |
| VPC-05 | Systems Manager access configuration; does not establish every administrative access control |
| VPC-06 | Security groups, network ACLs, route tables, and endpoint configuration |
| VPC-07 | Database security and encryption context; secret rotation evidence is not established by the consolidated CLI file alone |
| VPC-08 | Flow Logs configuration and delivery; this establishes telemetry, not active threat detection |
| VPC-09 | Terraform state and saved-plan exposure are assessed from documented repository handling practices; the consolidated CLI file does not establish local file protection |
| VPC-10 | Infrastructure configuration context; unauthorized modification prevention is not independently established by this file |
| VPC-11 | RDS Single-AZ configuration and availability limitations |
| VPC-12 | HTTP-only ALB listener configuration |

### 5.3 Architecture and security findings

The documented Project 02 architecture includes:

- Multi-AZ VPC network segmentation.
- Public, private application, and isolated database subnets.
- Private EC2 application instances without public IPv4 addresses.
- SSM Session Manager access without SSH or a bastion host.
- IMDSv2 requirement and encrypted EC2 volumes.
- Private, encrypted RDS PostgreSQL.
- Seven-day backup retention and deletion protection.
- Single-AZ database deployment.
- PostgreSQL TLS 1.3 with hostname verification.
- VPC Flow Logs delivered to CloudWatch Logs and S3.
- S3 Gateway endpoint associated with application and database route tables.
- HTTP-only ALB listener on port 80.

### 5.4 Limitations

- Flow Logs provide network telemetry; they do not independently establish active threat detection.
- RDS is Single-AZ.
- Client-to-ALB HTTPS is not configured.
- NAT Gateway is used for outbound access; interface endpoints are not configured.
- Terraform `.gitignore` rules do not encrypt or protect local state and backup files.
- The consolidated CLI evidence file does not independently establish every Terraform state-handling, Secrets Manager rotation, or log-retention detail.
- Do not claim database restoration or Multi-AZ failover has been tested unless separate evidence supports that conclusion.

## 6. Project 03 - CI/CD Security Pipeline

### 6.1 Available evidence

The reused Project 03 CLI evidence comes from the existing validation run `run-20261204-141551`.

It contains:

| Existing evidence | Description | Relevant threats |
|---|---|---|
| `pytest-unit-tests.log` | Local unit-test results | CICD-07 |
| `gitleaks-clean-scan.log` | Clean repository secret scan | CICD-04, CICD-06 |
| `pre-commit-gitleaks-scan.log` | Pre-commit Gitleaks validation | CICD-04, CICD-06 |
| `pip-audit-production.log` | Production dependency audit | CICD-05 |
| `pip-audit-development.log` | Development dependency audit | CICD-05 |
| `semgrep-sast-scan.log` | Static analysis validation | CICD-05, CICD-07 |
| `checkov-final.json` | Checkov final result | CICD-07 |
| `checkov-infrastructure-scan.log` | Infrastructure security scan | CICD-07 |
| `terraform-configuration-validation.log` | Terraform configuration validation | CICD-07 |
| `validation-summary.json` | Summary of local validation checks | CICD-07, CICD-10 |
| `validation-transcript.txt` | Combined validation transcript | CICD-05, CICD-06, CICD-07 |

### 6.2 Findings supported by the evidence

The existing validation summary records ten local checks with `PASS` status and exit code `0`:

- Pytest unit tests.
- Gitleaks clean scan.
- Pre-commit configuration validation.
- Pre-commit Gitleaks scan.
- Production pip-audit.
- Development pip-audit.
- Terraform formatting validation.
- Terraform configuration validation.
- Checkov infrastructure scan.
- Semgrep SAST scan.

The documented local results include:

- Three pytest tests passed.
- Synthetic secret detection by Gitleaks.
- Synthetic vulnerabilities detected by Semgrep.
- `pip-audit` reported no known vulnerabilities.
- Checkov reported 63 passed, 0 failed, 9 skipped, and 0 parse errors across 15 resources.
- Workflow YAML and static structure validation passed.

The workflow configuration and third-party action SHA pinning are documented in the Project 03 repository. The local validation logs do not independently establish hosted workflow execution or the security of every third-party action.

### 6.3 Threat traceability and limitations

| Threat ID | Evidence relationship and limitation |
|---|---|
| CICD-01 | Repository and workflow security context; account compromise resistance and repository governance are not established by local scan logs |
| CICD-02 | Workflow configuration and static validation; hosted enforcement is unverified |
| CICD-03 | Full commit SHA pinning is documented; pinning does not prove an action is trustworthy |
| CICD-04 | Gitleaks and pre-commit validation support secret-handling assessment; token permissions and runtime exposure require separate evidence |
| CICD-05 | pip-audit and Semgrep results support dependency and code-risk assessment; they do not prove all malicious dependencies are absent |
| CICD-06 | Gitleaks results support secret scanning; synthetic detection is not proof that every possible secret exposure is prevented |
| CICD-07 | Local test and security-tool results support validation coverage; hosted enforcement and merge blocking remain unverified |
| CICD-08 | Docker and Trivy workflow configuration is documented; local image build and Trivy execution were not completed |
| CICD-09 | Runner isolation and hardening are unverified |
| CICD-10 | Local validation artifacts exist; successful hosted execution and continuous evidence availability are unverified |

### 6.4 Limitations

The following remain unverified:

- Successful hosted GitHub Actions execution.
- Hosted Docker image build and Trivy scanning.
- Branch protection and required status checks.
- Merge-blocking behavior.
- Runner isolation and hardening.

Docker Engine was unavailable during local validation, so the Docker image build and Trivy scan were not run locally.

Do not present workflow configuration as proof of successful hosted execution.

## 7. Evidence Interpretation

A configuration record establishes what was configured or inspected at the time of collection. It does not automatically prove that a control is effective under all conditions.

A functional validation record supports only the specific behavior tested. It does not establish broader security guarantees beyond the test scope.

For each threat, distinguish among:

- Existing architecture or configuration.
- Behavior confirmed by validation.
- Partially validated controls.
- Proposed mitigations.
- Unverified controls and assumptions.

Proposed mitigations do not reduce the current residual risk score. Partially validated and unverified controls must be treated conservatively.

## 8. Sensitive Data Handling

The reused evidence must remain sanitized before publication.

Never commit:

- AWS access keys or secret keys.
- Session tokens.
- Passwords or database credentials.
- ExternalId values.
- Unredacted account identifiers or sensitive ARNs.
- Terraform state or saved plan files.
- Private keys, certificates, or secret configuration files.
- Unredacted application or workflow logs containing secrets.

Before publishing, inspect the complete output and confirm that sanitization has not removed information necessary to support the documented conclusion.

The presence of a sanitized placeholder does not establish that the original unredacted source was safe to publish. Review the actual files intended for GitHub.

## 9. Evidence Maintenance

Project 08 reuses evidence from Projects 01–03. The original evidence remains in each source project and should be treated as the authoritative source.

If source evidence is updated in a future project revision:

1. Review the updated source evidence.
2. Determine whether the change affects a Project 08 threat assessment.
3. Update the copied evidence only when necessary.
4. Preserve the source filename and provenance.
5. Reassess the relevant threat, control status, and residual risk if the new evidence changes the assessment.

Do not create new evidence solely to make the Project 08 directory appear more extensive.

## 10. Conclusion

The CLI evidence provides a traceable basis for assessing 28 threats across Projects 01, 02, and 03.

It connects the documented threat scenarios to existing architecture, security configuration, and validation records while preserving the limitations of each source project.

Together with the corresponding reused screenshots, this evidence supports the Project 08 threat models, risk register, threat-control mapping, and residual-risk assessment.