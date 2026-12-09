# Threat-Control Mapping

## 1. Purpose

This document maps identified threats to existing security controls and recommended mitigations across the three architectures assessed in Project 08:

- Project 01 - IAM Cross-Account Access
- Project 02 - VPC Infrastructure as Code
- Project 03 - CI/CD Security Pipeline

The mapping provides traceability between threat scenarios, security controls, validation evidence, and residual risks.

It distinguishes implemented controls from recommendations and controls whose effectiveness has not been established.

## 2. Control Status Definitions

| Status | Meaning |
|---|---|
| Implemented | The control is documented as configured or present in the architecture |
| Validated | The control's expected behavior has been supported by a documented validation |
| Partially validated | Some aspects were validated, but full effectiveness or coverage remains unverified |
| Proposed | The control is recommended but is not established as implemented |
| Unverified | Available evidence does not establish the control's configuration or effectiveness |
| Not applicable | The control does not apply to the documented architecture or scope |

A control should only be marked Validated when supporting evidence exists. Recommendations must not be presented as completed security controls.

## 3. Project 01 - IAM Cross-Account Access

| Threat ID | Threat scenario | Existing control | Status | Recommended mitigation |
|---|---|---|---|---|
| IAM-01 | Compromise of the source IAM credentials | Source policy restricts role assumption to one target role | Validated | Protect credentials, enforce MFA where appropriate, and review identity activity |
| IAM-02 | Weakening or unauthorized modification of the target trust policy | Target trust identifies the source IAM user and requires the expected ExternalId condition | Validated | Monitor trust-policy changes and restrict administrative permissions |
| IAM-03 | ExternalId disclosure or misuse | ExternalId condition is required in the target trust policy | Validated | Protect configuration values and review role-assumption activity |
| IAM-04 | Excessive permissions attached to the target role | Dedicated read-only IAM managed policy; no inline policy | Validated | Review policy changes and periodically reassess permissions |
| IAM-05 | Insufficient attribution of cross-account activity | IAM and STS activity can provide audit evidence; operational CloudTrail alerting, retention, and review are not established | Unverified | Configure and validate audit coverage, retention, alerting, and review |
| IAM-06 | Disruption of cross-account audit access | Dedicated cross-account role and restricted trust relationship | Validated | Monitor configuration changes and document recovery procedures |

### Project 01 Evidence References

Relevant documented validation includes:

- Correct ExternalId role assumption succeeded.
- Incorrect ExternalId role assumption was denied.
- Assumed-role identity was verified.
- IAM inspection operations succeeded.
- `iam:CreateRole` was denied.
- The target role had one attached managed policy and no inline policies.

MFA configuration and operational CloudTrail monitoring are not established by this evidence.

The S3 `ListBuckets` test was not verified because the account was not signed up for S3. S3 access must not be represented as a validated capability.

## 4. Project 02 - VPC Infrastructure as Code

| Threat ID | Threat scenario | Existing control | Status | Recommended mitigation |
|---|---|---|---|---|
| VPC-01 | Unauthorized access through the public application entry point | Internet-facing ALB with application instances in private subnets and ingress restricted through the ALB security group | Validated | Review application exposure, application-layer security, and workload permissions |
| VPC-02 | Unauthorized direct access to application instances | Private EC2 instances with no public IPv4 addresses; application ingress restricted to the ALB security group | Validated | Continuously review security-group rules and verify that direct access paths remain restricted |
| VPC-03 | Unauthorized database access | Private RDS PostgreSQL in isolated database subnets; database ingress restricted to the application security group | Validated | Review database identities, permissions, and access activity |
| VPC-04 | Compromise of an application instance | Private instances, IMDSv2 requirement, encrypted root volumes, and restricted application ingress | Validated | Harden workloads, review instance-role permissions, and implement runtime monitoring |
| VPC-05 | Theft or misuse of administrative access | Systems Manager Session Manager; no SSH or bastion access | Validated | Enforce MFA where appropriate and review SSM permissions and session activity |
| VPC-06 | Security-group or network ACL misconfiguration | Separate security groups and custom network ACLs managed through the infrastructure configuration | Validated | Automate network-policy validation and monitor rule changes |
| VPC-07 | Exposure of database credentials | RDS-managed master credentials in Secrets Manager with automatic rotation | Validated | Monitor secret access and apply least-privilege database permissions |
| VPC-08 | Inadequate network activity detection | VPC Flow Logs capture traffic and deliver records to CloudWatch Logs and S3 | Partially validated | Establish active alerting, investigation, and review procedures; Flow Logs alone do not establish active threat detection |
| VPC-09 | Terraform state or saved plan exposure | Terraform state, backups, variable files, and saved plans are excluded from Git tracking through `.gitignore` | Partially validated | Protect local files with appropriate access controls and encryption; securely manage remote state and backups where applicable |
| VPC-10 | Unauthorized infrastructure modification | Terraform-managed infrastructure and configuration validation checks | Implemented | Restrict infrastructure modification permissions, review changes, and introduce drift detection |
| VPC-11 | Database availability disruption | RDS automated backups with seven-day retention and deletion protection; Single-AZ deployment | Partially validated | Evaluate availability requirements, recovery procedures, backup restoration, and Multi-AZ deployment where justified |
| VPC-12 | Unencrypted client-to-ALB traffic | HTTP listener on port 80; client-to-ALB HTTPS is not configured | Implemented | Configure ACM-backed HTTPS and redirect or reject plaintext traffic |

### Project 02 Evidence References

Relevant documented validation includes:

- Terraform formatting and validation.
- VPC, subnet, route, security-group, and network ACL inspection.
- EC2 instances have no public IPv4 addresses.
- SSM managed-instance status.
- Application health endpoint response.
- RDS availability, encryption, and private-access configuration.
- Secrets Manager integration and credential rotation configuration.
- PostgreSQL TLS 1.3 with hostname verification.
- VPC Flow Logs configuration and destination inspection.

Important limitations:

- The ALB accepts HTTP only; HTTPS is not configured.
- RDS uses Single-AZ deployment.
- Flow Logs do not independently establish active threat detection.
- SSM and CloudWatch access use NAT rather than dedicated interface endpoints.
- Flow Logs are stored in both CloudWatch Logs and S3.
- `.gitignore` prevents selected files from being tracked by Git but does not encrypt or protect local files.
- No claim of independently validated Terraform state encryption or remote-state protection is made.

## 5. Project 03 - CI/CD Security Pipeline

| Threat ID | Threat scenario | Existing control | Status | Recommended mitigation |
|---|---|---|---|---|
| CICD-01 | Compromise of a developer or repository account | Automated security checks and restricted global workflow permissions | Partially validated | Verify branch protection, review requirements, and least-privilege repository access |
| CICD-02 | Unauthorized workflow modification | Defined workflow triggers and global `contents: read` permission | Implemented | Protect workflow definitions, review workflow changes, and safely handle untrusted input |
| CICD-03 | Compromise of a third-party GitHub Action | Third-party actions pinned to full commit SHAs | Implemented | Review action provenance and periodically reassess pinned versions |
| CICD-04 | Exposure or misuse of workflow tokens and secrets | Global `contents: read` permission; no AWS deployment credential flow or deployment stage is established | Partially validated | Apply least-privilege token permissions, protect secrets, and review token exposure and workflow access |
| CICD-05 | Vulnerable or malicious software dependency | `pip-audit` and Semgrep checks; local dependency audit reported no known vulnerabilities | Validated | Review dependency updates and establish a vulnerability remediation process |
| CICD-06 | Secret exposure through source code or build logs | Gitleaks scanning; synthetic secret detected during local validation | Validated | Protect repository secrets, rotate exposed credentials, and review scan findings |
| CICD-07 | Incomplete or bypassed security validation | Multiple automated security jobs are defined; local validation was performed, but hosted execution and merge enforcement are not established | Partially validated | Verify hosted workflow execution, branch protection, required status checks, and merge enforcement |
| CICD-08 | Container image vulnerability or unsafe runtime configuration | Docker build, non-root verification, and Trivy scan are configured in the workflow | Partially validated | Verify hosted image build and Trivy execution and establish vulnerability remediation criteria |
| CICD-09 | Compromise of the GitHub Actions runner | Third-party actions are pinned to full commit SHAs and workflow permissions are restricted | Unverified | Review runner trust, minimize credential exposure, isolate sensitive execution, and assess runner security controls |
| CICD-10 | Loss of pipeline availability or security evidence | Workflow triggers and automated security jobs are defined; hosted execution and operational evidence review are not established | Unverified | Validate hosted execution, retain and review workflow evidence, and document recovery procedures |

### Project 03 Evidence References

Relevant local validation includes:

- Three pytest tests passed.
- Synthetic secret detection by Gitleaks.
- Synthetic vulnerabilities detected by Semgrep.
- `pip-audit` reported no known vulnerabilities.
- Checkov reported 63 passed, 0 failed, 9 skipped, 0 parse errors, across 15 resources.
- Workflow YAML and static structure validation passed.
- Third-party actions are pinned to full commit SHAs.

Important limitations:

- Hosted GitHub Actions execution is not established.
- Hosted Docker build and Trivy execution are not established.
- Docker Engine was unavailable during local validation.
- Branch protection and required status checks are unverified.
- Merge-blocking behavior is unverified.
- No AWS deployment stage or AWS credential flow is established in the documented workflow.

## 6. Cross-Project Control Themes

| Security theme | Related controls | Primary objective |
|---|---|---|
| Least privilege | IAM policies, instance roles, workflow permissions | Limit the impact of compromised identities |
| Identity and access governance | IAM trust policies, SSM permissions, repository access | Prevent unauthorized access |
| Network segmentation | Private subnets, security groups, network ACLs | Restrict access between network tiers |
| Data protection | Secrets Manager, database encryption, TLS, encrypted EC2 volumes | Protect credentials and sensitive information |
| Configuration integrity | Terraform, IAM policy review, workflow SHA pinning | Reduce unauthorized or unsafe changes |
| Security validation | Semgrep, Gitleaks, pip-audit, Checkov, Trivy configuration | Detect known security weaknesses |
| Monitoring and accountability | CloudTrail, VPC Flow Logs, GitHub Actions logs | Support detection and investigation |

## 7. Evidence and Traceability

The following project documents provide detailed context:

| Source document | Purpose |
|---|---|
| `models/iam-threat-model.md` | Project 01 threats, scoring, and treatment |
| `models/vpc-threat-model.md` | Project 02 threats, scoring, and treatment |
| `models/cicd-threat-model.md` | Project 03 threats, scoring, and treatment |
| `diagrams/iam-trust-boundaries.md` | IAM trust boundaries and authorization flow |
| `diagrams/vpc-data-flow.md` | VPC data flows and network boundaries |
| `diagrams/cicd-data-flow.md` | CI/CD workflow stages and trust boundaries |
| `risk-assessment/risk-register.md` | Consolidated threat inventory |
| `risk-assessment/risk-matrix.md` | Risk scoring methodology |

## 8. Review Requirements

Review the mapping whenever:

- IAM principals, role trust policies, or permissions change.
- VPC routes, security groups, network ACLs, or workload identities change.
- Database access, credentials, or encryption settings change.
- GitHub workflow permissions, triggers, or third-party actions change.
- New security validation tools are introduced or existing checks are removed.
- New evidence changes the confidence in an existing control.

A change in control status must be supported by updated configuration or validation evidence.

## 9. Conclusion

This mapping connects the threats identified in Projects 01, 02, and 03 to their documented controls, validation evidence, and recommended mitigations.

It helps distinguish controls that are implemented and validated from those that are partial, proposed, or unverified. This distinction is essential for accurate residual-risk assessment and defensible security documentation.