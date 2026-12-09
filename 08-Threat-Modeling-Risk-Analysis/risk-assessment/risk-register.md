# Consolidated Threat Risk Register

## 1. Purpose

This register consolidates the threats identified in the three architecture-specific threat models:

- Project 01 - IAM Cross-Account Access
- Project 02 - VPC Infrastructure as Code
- Project 03 - CI/CD Security Pipeline

It provides a central view of threat scenarios, affected assets, STRIDE classifications, existing controls, recommended treatments, and residual-risk considerations.

The architecture-specific threat models remain the detailed source documents for individual threat definitions, scoring, and assessment rationale.

## 2. Risk Assessment Method

Risk is calculated using:

**Risk Score = Likelihood × Impact**

Both Likelihood and Impact use a scale from 1 to 5.

| Score | Risk level |
|---:|---|
| 1–4 | Low |
| 5–9 | Medium |
| 10–16 | High |
| 17–25 | Critical |

Each threat model contains its detailed inherent and residual risk scores. Those model-specific scores are the authoritative scoring records; this consolidated register does not independently recalculate or override them.

## 3. Consolidated Risk Register

### 3.1 Project 01 - IAM Cross-Account Access

| Risk ID | Threat scenario | STRIDE | Primary affected asset | Existing control | Recommended treatment |
|---|---|---|---|---|---|
| IAM-01 | Compromise of the source IAM credentials enables unauthorized use of the source identity and its permissions | Spoofing, Elevation of Privilege | Source IAM identity and credentials | Source policy restricts role assumption to one target role | Protect credentials, enforce MFA where appropriate, and review identity activity |
| IAM-02 | Weakening or unauthorized modification of the target trust policy permits unintended principals to assume the role | Tampering, Elevation of Privilege | Target role trust policy | Trust policy identifies the source IAM user and requires an ExternalId condition | Monitor trust-policy changes and restrict administrative permissions |
| IAM-03 | ExternalId disclosure or misuse weakens the additional cross-account trust condition | Spoofing, Information Disclosure | ExternalId configuration and cross-account trust relationship | Target trust policy requires the expected ExternalId condition | Protect configuration values and review role-assumption activity |
| IAM-04 | Excessive permissions attached to the target role allow actions beyond the intended audit scope | Elevation of Privilege | Target role permissions | Dedicated read-only IAM managed policy; no inline policy | Review attached policies and monitor permission changes |
| IAM-05 | Insufficient attribution of cross-account activity limits investigation of role assumptions and API actions | Repudiation | IAM and STS audit records | Identity and authorization activity can provide audit evidence; operational CloudTrail alerting, retention, and review are not established | Establish and validate CloudTrail coverage, retention, alerting, and review |
| IAM-06 | Disruption of cross-account audit access prevents intended role assumption and audit operations | Denial of Service, Tampering | Cross-account audit role and trust configuration | Dedicated cross-account role and restricted trust relationship | Monitor configuration changes and maintain documented recovery procedures |

**Detailed assessment:** `models/iam-threat-model.md`

### 3.2 Project 02 - VPC Infrastructure as Code

| Risk ID | Threat scenario | STRIDE | Primary affected asset | Existing control | Recommended treatment |
|---|---|---|---|---|---|
| VPC-01 | Unauthorized access through the public application entry point exposes the application to unintended requests | Spoofing, Elevation of Privilege | Internet-facing ALB and application entry point | Application instances are private, have no public IPv4 addresses, and accept application traffic from the ALB security group | Strengthen application-layer access controls, review exposed application functionality, and validate ingress restrictions |
| VPC-02 | Unauthorized direct access to application instances bypasses the intended load-balancer entry point | Elevation of Privilege, Information Disclosure | Private EC2 application instances | EC2 instances have no public IPv4 addresses; application security-group ingress is restricted to the ALB security group | Continuously review security-group rules and verify that application instances remain inaccessible through unintended paths |
| VPC-03 | Unauthorized database access exposes or modifies protected application data | Elevation of Privilege, Information Disclosure | RDS PostgreSQL database | RDS is private, placed in isolated database subnets, and permits database ingress from the application security group | Review database identities, permissions, security-group rules, and access activity |
| VPC-04 | Compromise of an application instance exposes workload permissions or accessible data | Elevation of Privilege, Information Disclosure | EC2 application instances, instance roles, and application data | Private instances, IMDSv2 requirement, encrypted root volumes, and restricted network ingress | Harden workloads, review instance-role permissions, and implement appropriate runtime monitoring |
| VPC-05 | Theft or misuse of administrative access allows unauthorized management of EC2 instances or infrastructure | Spoofing, Elevation of Privilege | Administrative identities and Systems Manager access | Systems Manager Session Manager is used; no SSH or bastion access is configured | Enforce MFA where appropriate, restrict administrative permissions, and review SSM session activity |
| VPC-06 | Security-group or network ACL misconfiguration weakens network segmentation and exposes protected resources | Tampering, Elevation of Privilege, Information Disclosure | VPC network boundaries and security-group rules | Separate network tiers and security groups with Terraform-managed configuration | Automate network-policy validation, review rule changes, and detect unintended exposure |
| VPC-07 | Exposure of database credentials enables unauthorized database authentication or access | Spoofing, Information Disclosure | Secrets Manager credentials and RDS PostgreSQL | RDS-managed master credentials in Secrets Manager with automatic rotation | Monitor secret access, maintain least-privilege database identities, and periodically validate rotation |
| VPC-08 | Inadequate network activity detection delays identification and investigation of suspicious traffic | Repudiation | VPC Flow Logs, CloudWatch Logs, and S3 network telemetry | VPC Flow Logs capture all traffic and deliver records to CloudWatch Logs and S3 | Establish active alerting, investigation procedures, and appropriate log review; Flow Logs alone do not provide active threat detection |
| VPC-09 | Exposure of Terraform state or saved plans reveals sensitive infrastructure configuration or values | Information Disclosure | Terraform state, saved plans, variables, and local project files | Terraform state, backups, variable files, and plans are excluded from Git tracking through `.gitignore` | Protect local files and state with appropriate access controls and encryption; securely manage any remote state and backups |
| VPC-10 | Unauthorized infrastructure modification changes network, workload, or database security configuration | Tampering, Elevation of Privilege | Terraform-managed AWS infrastructure and deployment permissions | Infrastructure is managed through Terraform and its configuration validation checks | Restrict infrastructure modification permissions, review changes, and introduce drift detection |
| VPC-11 | Database availability disruption prevents application access to persistent data | Denial of Service | RDS PostgreSQL and application data availability | RDS automated backups with a seven-day retention period and deletion protection; deployment is Single-AZ | Evaluate availability requirements, recovery procedures, backup restoration, and multi-AZ deployment where justified |
| VPC-12 | Unencrypted client-to-ALB traffic exposes data in transit to interception or modification | Information Disclosure, Tampering | Client-to-ALB connection and public ALB listener | HTTP listener on port 80; client-to-ALB HTTPS is not configured | Configure ACM-backed HTTPS and redirect or reject plaintext traffic |

**Detailed assessment:** `models/vpc-threat-model.md`

### 3.3 Project 03 - CI/CD Security Pipeline

| Risk ID | Threat scenario | STRIDE | Primary affected asset | Existing control | Recommended treatment |
|---|---|---|---|---|---|
| CICD-01 | Compromise of a developer or repository account enables unauthorized source-code or repository changes | Spoofing, Tampering, Elevation of Privilege | Developer identities and GitHub repository | Automated security checks and restricted global workflow permissions | Enforce branch protection, review requirements, and least-privilege repository access |
| CICD-02 | Unauthorized workflow modification changes pipeline behavior or introduces malicious execution steps | Tampering, Elevation of Privilege | GitHub Actions workflow definitions | Workflow triggers are defined and global workflow permissions are restricted to `contents: read` | Review workflow changes, protect workflow definitions, and require appropriate code review |
| CICD-03 | Compromise of a third-party GitHub Action introduces unintended code execution in the workflow runner | Spoofing, Tampering | Third-party GitHub Actions and workflow execution environment | Third-party actions are pinned to full commit SHAs | Review action provenance, reassess pinned versions, and maintain a controlled action dependency policy |
| CICD-04 | Exposure or misuse of workflow tokens and secrets enables unauthorized repository or workflow operations | Spoofing, Information Disclosure, Elevation of Privilege | GitHub Actions tokens, workflow secrets, and execution environment | Global `contents: read` permission; no AWS deployment credentials or deployment stage are established in the documented workflow | Apply least-privilege token permissions, protect secrets, and review token exposure and workflow access |
| CICD-05 | Vulnerable or malicious software dependencies introduce exploitable or unauthorized behavior into the application | Tampering, Elevation of Privilege | Application dependencies and package supply chain | `pip-audit` and Semgrep checks; local dependency audit reported no known vulnerabilities | Review dependency updates, assess vulnerability findings, and maintain a remediation process |
| CICD-06 | Secret exposure through source code or build logs discloses sensitive credentials or configuration | Information Disclosure, Spoofing | Repository content, build logs, and sensitive configuration | Gitleaks is included in the workflow and was locally validated using a synthetic secret | Protect repository secrets, rotate exposed credentials, and review scanning coverage and findings |
| CICD-07 | Incomplete or bypassed security validation allows changes to proceed without the intended security checks | Tampering, Elevation of Privilege | CI/CD validation jobs and repository merge process | Multiple automated security jobs are defined; local validation supports several checks, while branch protection and required status checks remain unverified | Verify hosted workflow execution and enforce required status checks and protected merge controls |
| CICD-08 | Container image vulnerabilities or unsafe runtime configuration introduce exploitable behavior into the build artifact | Tampering, Elevation of Privilege | Container image and runtime configuration | Docker build, non-root verification, and Trivy scanning are configured in the workflow; successful image build and scan execution are not established | Validate hosted image builds and Trivy execution, define vulnerability remediation criteria, and review runtime configuration |
| CICD-09 | Compromise of the GitHub Actions runner exposes workflow execution, source code, tokens, or build artifacts | Spoofing, Tampering, Information Disclosure, Elevation of Privilege | GitHub Actions runner and execution environment | Third-party actions are pinned to full commit SHAs and workflow permissions are restricted | Review runner trust, minimize credential exposure, isolate sensitive execution, and assess runner security controls |
| CICD-10 | Loss of pipeline availability or security evidence interrupts validation or prevents investigation of pipeline activity | Denial of Service, Repudiation | GitHub Actions workflow availability and execution records | Workflow triggers and automated security jobs are defined; hosted execution and operational evidence review are not established | Validate hosted execution, retain and review relevant workflow evidence, and document recovery procedures |

**Detailed assessment:** `models/cicd-threat-model.md`

## 4. Cross-Project Risk Themes

Several threat categories affect more than one architecture.

| Risk theme | Related risks | Security concern |
|---|---|---|
| Identity compromise | IAM-01, IAM-02, VPC-05, CICD-01 | Compromised identities may obtain unauthorized access or modify protected resources |
| Excessive permissions | IAM-04, VPC-04, VPC-05, VPC-10, CICD-04 | Excessive identity, administrative, or workflow permissions expand the impact of compromise |
| Configuration integrity | IAM-02, IAM-04, VPC-06, VPC-10, CICD-02, CICD-07 | Unauthorized or unreviewed changes may weaken security controls |
| Information disclosure | IAM-03, VPC-07, VPC-09, VPC-12, CICD-04, CICD-06, CICD-08 | Credentials, infrastructure configuration, application data, or sensitive information may be exposed |
| Insufficient detection and attribution | IAM-05, VPC-08, CICD-10 | Missing, incomplete, or unreviewed evidence delays investigation |
| Service disruption | IAM-06, VPC-11, CICD-10 | Unauthorized changes, infrastructure failures, or pipeline interruptions affect availability |

## 5. Risk Treatment Categories

Each threat should receive one of the following treatment decisions:

| Treatment | Meaning |
|---|---|
| Mitigate | Apply or strengthen security controls to reduce risk |
| Avoid | Remove the activity or design choice that creates the risk |
| Transfer | Allocate part of the risk through an appropriate third-party arrangement |
| Accept | Retain the risk with documented justification and appropriate approval |

A recommendation is not evidence that a control has been implemented. Control status must be supported by the relevant architecture, configuration, or validation evidence.

## 6. Risk Ownership and Review

| Area | Review responsibility |
|---|---|
| IAM and cross-account access | Review source permissions, target trust, role policies, and privileged identity activity |
| VPC and infrastructure | Review network boundaries, workload permissions, database exposure, Terraform state protection, and infrastructure changes |
| CI/CD pipeline | Review workflow permissions, repository governance, dependencies, runner security, and scan enforcement |
| Consolidated register | Review risk scores, treatment decisions, residual risks, and changes in architecture |

Where one person performs multiple responsibilities, this should not be represented as an independent security review.

## 7. Important Risk Considerations

The following limitations must remain visible when interpreting this register:

- Project 01 does not establish MFA configuration or operational CloudTrail alerting, retention, and review.
- Project 01's S3 `ListBuckets` test was not verified because the account was not signed up for S3.
- Project 02 uses an HTTP-only ALB listener; client-to-ALB HTTPS is not established.
- Project 02 uses a Single-AZ RDS deployment.
- Project 02 Flow Logs provide network telemetry but do not independently establish active threat detection.
- Project 02 `.gitignore` rules exclude Terraform state and related files from Git tracking but do not encrypt or protect local files.
- Project 03 hosted workflow execution and successful hosted Trivy scanning are not established.
- Project 03 branch protection, required status checks, and merge-blocking behavior remain unverified.
- Project 03 has no AWS deployment stage in the documented workflow.
- Project 03 Docker image build and Trivy execution were not validated locally because Docker Engine was unavailable.

These limitations should be reflected in residual-risk assessments and should not be described as completed controls.

## 8. Conclusion

This register provides a consolidated view of the threats identified across Projects 01, 02, and 03.

The architecture-specific threat models remain authoritative for detailed threat definitions, risk scoring, and rationale. The consolidated register supports prioritization, cross-project comparison, treatment tracking, and periodic review.

Risk assessments should be revisited whenever architecture, identity permissions, network boundaries, workflow configuration, or security controls change.