# Residual Risk Assessment

## 1. Purpose

This document evaluates the risks that remain after considering the documented security controls in:

- Project 01 - IAM Cross-Account Access
- Project 02 - VPC Infrastructure as Code
- Project 03 - CI/CD Security Pipeline

The objective is to identify remaining exposure, explain control limitations, and recommend further risk treatment.

Residual risk is assessed using the portfolio's Likelihood × Impact methodology. The detailed numerical scores remain in the individual threat models.

## 2. Assessment Principles

Residual risk is not eliminated simply because a security control exists.

This assessment follows five principles:

1. Only documented controls are considered existing controls.
2. Control effectiveness must be supported by available validation evidence.
3. Proposed mitigations do not reduce the current residual-risk score.
4. Partially validated and unverified controls are treated conservatively.
5. Residual risk must be reviewed when architecture, exposure, or security controls change.

## 3. Project 01 - IAM Cross-Account Access

### 3.1 Remaining Risk Areas

| Risk ID | Residual risk | Existing protection | Remaining limitation | Recommended treatment |
|---|---|---|---|---|
| IAM-01 | Compromise of the source IAM credentials | Source policy restricts role assumption to one target role | A compromised authorized identity can still initiate permitted role assumptions | Protect credentials, enforce MFA where appropriate, and monitor identity activity |
| IAM-02 | Weakening or unauthorized modification of the target trust policy | Target trust identifies the source IAM user and requires the expected ExternalId condition | Administrative changes can weaken the trust relationship | Monitor trust-policy changes and restrict administrative permissions |
| IAM-03 | ExternalId disclosure or misuse | ExternalId condition is required in the target trust policy | ExternalId is an additional trust condition and does not replace source identity authentication | Protect configuration values and monitor role-assumption activity |
| IAM-04 | Excessive permissions attached to the target role | Dedicated read-only IAM managed policy; no inline policy | Future policy changes could broaden access | Review attached policies and monitor permission changes |
| IAM-05 | Insufficient attribution of cross-account activity | IAM authorization and STS activity can provide audit evidence | Operational CloudTrail alerting, retention, and review are not established | Configure and validate audit coverage, retention, alerting, and review |
| IAM-06 | Disruption of cross-account audit access | Dedicated cross-account role and restricted trust relationship | Unauthorized or accidental changes may interrupt access | Monitor role and trust-policy changes and document recovery procedures |

### 3.2 Key Residual Concerns

**Identity protection**

The source IAM identity remains a critical trust component. Restricting its role-assumption permission limits the available access path but does not prevent misuse if the identity itself is compromised.

**Trust relationship integrity**

The target role's trust policy and attached permissions must remain protected against unauthorized modification. The ExternalId condition provides an additional trust condition but does not replace protection of the source identity or target account administration.

**Auditability**

The documented validation confirms authorization behavior, including successful role assumption with the correct ExternalId and denial with an incorrect ExternalId. It does not establish operational CloudTrail alerting, retention, or review.

### 3.3 Recommended Priorities

- Review source and target IAM permissions periodically.
- Monitor changes to trust policies and attached role policies.
- Establish and validate appropriate CloudTrail monitoring and retention.
- Review source identity protection and MFA requirements.
- Maintain documented recovery procedures for role misconfiguration.
- Review cross-account activity and investigate unexpected role assumptions.

## 4. Project 02 - VPC Infrastructure as Code

### 4.1 Remaining Risk Areas

| Risk ID | Residual risk | Existing protection | Remaining limitation | Recommended treatment |
|---|---|---|---|---|
| VPC-01 | Unauthorized access through the public application entry point | Internet-facing ALB; EC2 application instances are private and have no public IPv4 addresses | The public application entry point remains exposed to application-layer attacks and unauthorized requests | Review application security, validate ingress rules, and implement appropriate application-layer protections |
| VPC-02 | Unauthorized direct access to application instances | Private EC2 instances with no public IPv4 addresses; application ingress restricted to the ALB security group | Misconfiguration or changes to network rules could introduce unintended access paths | Continuously review security-group rules and validate that direct access remains restricted |
| VPC-03 | Unauthorized database access | Private RDS PostgreSQL in isolated database subnets; database ingress restricted to the application security group | A compromised authorized application workload may still access the database | Review database identities, permissions, and access activity |
| VPC-04 | Compromise of an application instance | Private instances, IMDSv2 requirement, encrypted root volumes, and restricted application ingress | Application vulnerabilities or compromised workloads may still allow misuse of assigned permissions | Harden workloads, review instance-role permissions, and implement runtime monitoring |
| VPC-05 | Theft or misuse of administrative access | Systems Manager Session Manager; no SSH or bastion access | Compromised or misused authorized administrative identities may still establish management sessions | Enforce MFA where appropriate and review SSM permissions and session activity |
| VPC-06 | Security-group or network ACL misconfiguration | Separate security groups and Terraform-managed network configuration | Configuration changes or out-of-band modifications may weaken network segmentation | Automate network-policy validation and monitor security-group and network ACL changes |
| VPC-07 | Exposure of database credentials | RDS-managed master credentials in Secrets Manager with automatic rotation | Compromised authorized identities or workloads may retrieve or misuse credentials | Monitor secret access and apply least-privilege database permissions |
| VPC-08 | Inadequate network activity detection | VPC Flow Logs capture traffic and deliver records to CloudWatch Logs and S3 | Flow Logs provide telemetry but do not independently establish active threat detection or investigation | Establish active alerting, investigation, and review procedures |
| VPC-09 | Terraform state or saved plan exposure | Terraform state, backups, variable files, and saved plans are excluded from Git tracking through `.gitignore` | Git ignore rules do not encrypt or protect local files, backups, or other copies | Protect local files with appropriate access controls and encryption; securely manage state and backups |
| VPC-10 | Unauthorized infrastructure modification | Terraform-managed infrastructure and configuration validation checks | Unauthorized changes and out-of-band modifications may weaken the intended architecture | Restrict infrastructure modification permissions, review changes, and introduce drift detection |
| VPC-11 | Database availability disruption | RDS automated backups with seven-day retention and deletion protection | Single-AZ deployment does not provide Multi-AZ availability; destructive or disruptive actions may still affect service availability | Evaluate availability requirements, validate restoration procedures, and consider Multi-AZ deployment where justified |
| VPC-12 | Unencrypted client-to-ALB traffic | ALB HTTP listener on port 80 | Client-to-ALB traffic is not protected by HTTPS | Configure ACM-backed HTTPS and redirect or reject plaintext traffic |

### 4.2 Key Residual Concerns

**Client-to-ALB transport security**

**Critical residual concern**

The ALB currently accepts HTTP on port 80 without an HTTPS listener. Client-to-ALB traffic is therefore not protected by TLS at that boundary.

This remains an important exposure even though the application instances and database have separate network protections. The PostgreSQL TLS configuration protects the database connection and does not provide encryption for the separate client-to-ALB connection.

**Workload compromise**

Private subnet placement, restricted security-group ingress, IMDSv2, and encrypted root volumes reduce several forms of exposure. However, they do not eliminate the possibility of application compromise or misuse of an authorized instance role.

**Administrative access**

SSM Session Manager removes the need for public SSH access and a bastion host. However, administrative access still depends on the security of authorized identities, IAM permissions, and session governance.

**Monitoring and investigation**

Flow Logs provide useful network telemetry, but their presence does not establish active alerting, threat detection, or incident response. Operational monitoring and investigation procedures remain important areas for improvement.

**Infrastructure governance and state protection**

Terraform provides a consistent infrastructure definition, but configuration drift and unauthorized out-of-band changes remain possible without continuous validation.

Excluding state and plan files from Git reduces accidental repository exposure but does not protect local files, backups, or copies stored elsewhere.

**Database availability**

RDS deletion protection and automated backups provide useful safeguards. However, the documented Single-AZ deployment remains a potential availability limitation. Backup configuration alone does not establish that restoration procedures have been successfully tested.

### 4.3 Recommended Priorities

- Configure HTTPS on the ALB using ACM.
- Review and reduce application instance-role permissions.
- Establish active monitoring for relevant network and administrative events.
- Introduce automated Terraform drift detection.
- Review security-group and network ACL changes.
- Protect Terraform state, saved plans, variable files, and backups.
- Validate database access controls and TLS configuration periodically.
- Review destructive permissions and infrastructure recovery procedures.
- Evaluate database availability requirements and validate backup restoration.

## 5. Project 03 - CI/CD Security Pipeline

### 5.1 Remaining Risk Areas

| Risk ID | Residual risk | Existing protection | Remaining limitation | Recommended treatment |
|---|---|---|---|---|
| CICD-01 | Compromise of a developer or repository account | Automated security jobs and restricted global workflow permissions | Branch protection, required status checks, and repository access enforcement are unverified | Verify repository protection, review requirements, and least-privilege repository access |
| CICD-02 | Unauthorized workflow modification | Defined workflow triggers and global `contents: read` permission | Unauthorized changes to workflow definitions may weaken pipeline behavior | Protect workflow definitions, review workflow changes, and safely handle untrusted input |
| CICD-03 | Compromise of a third-party GitHub Action | Third-party actions pinned to full commit SHAs | A pinned action is not automatically trustworthy or free of vulnerabilities | Review action provenance and periodically reassess pinned versions |
| CICD-04 | Exposure or misuse of workflow tokens and secrets | Global `contents: read` permission; no AWS deployment credential flow or deployment stage is established | Workflow token exposure or misuse remains possible; hosted execution and secret-handling behavior are not fully validated | Apply least-privilege token permissions, protect secrets, and review token exposure and workflow access |
| CICD-05 | Vulnerable or malicious software dependency | `pip-audit` and Semgrep checks; local dependency audit reported no known vulnerabilities | Scanning cannot guarantee detection of every vulnerability or malicious dependency | Review dependency updates and establish a vulnerability remediation process |
| CICD-06 | Secret exposure through source code or build logs | Gitleaks scanning; synthetic secret detected during local validation | Secret scanning does not guarantee complete detection, and hosted log exposure has not been fully assessed | Protect repository secrets, review scan findings, and establish credential rotation procedures |
| CICD-07 | Incomplete or bypassed security validation | Multiple automated security jobs are defined and local validation was performed | Hosted execution, branch protection, required status checks, and merge enforcement are unverified | Verify hosted workflow execution, branch protection, required status checks, and merge enforcement |
| CICD-08 | Container image vulnerability or unsafe runtime configuration | Docker build, non-root verification, and Trivy scan are configured in the workflow | Docker build and Trivy execution were not validated locally because Docker Engine was unavailable; hosted execution is not established | Verify hosted image build and Trivy execution and establish vulnerability remediation criteria |
| CICD-09 | Compromise of the GitHub Actions runner | Third-party actions are pinned to full commit SHAs and workflow permissions are restricted | Runner isolation, hardening, and resistance to compromise have not been established | Review runner trust, minimize credential exposure, isolate sensitive execution, and assess runner security controls |
| CICD-10 | Loss of pipeline availability or security evidence | Workflow triggers and automated security jobs are defined | Hosted execution, operational evidence retention, and review procedures are not established | Validate hosted execution, retain and review workflow evidence, and document recovery procedures |

### 5.2 Key Residual Concerns

**Repository governance**

Security jobs are defined, but branch protection and required status checks are unverified. Without enforced repository governance, the existence of a workflow does not prove that insecure changes are prevented from being merged.

**Workflow integrity**

Workflow definitions and triggers determine which security checks execute. Unauthorized changes to workflow files or unsafe handling of untrusted input could weaken the intended validation process.

**Hosted pipeline validation**

Local tests and scanning results provide evidence of individual security checks. They do not establish successful hosted GitHub Actions execution or successful hosted Trivy scanning.

**Third-party action and dependency trust**

Full commit SHA pinning improves action version integrity but does not independently prove that an action is trustworthy or free of vulnerabilities. Dependency scanning also has limitations and cannot guarantee detection of every malicious or vulnerable component.

**Runner security**

The documented workflow uses restricted permissions and pinned third-party actions. These measures do not establish runner isolation, hardening, or protection against compromise of the execution environment.

**Pipeline evidence and availability**

Workflow definitions alone do not establish that hosted executions completed successfully or that security evidence is retained and reviewed. Hosted execution and operational evidence governance remain unverified.

### 5.3 Recommended Priorities

- Verify branch protection and required status checks.
- Validate hosted workflow execution.
- Verify Docker build and Trivy scanning in the hosted environment.
- Review workflow permissions at both workflow and job levels.
- Protect workflow definitions and review changes.
- Review third-party action provenance.
- Establish a repeatable dependency remediation process.
- Assess runner isolation and security configuration.
- Review repository and workflow audit evidence.
- Document pipeline recovery and evidence-retention procedures.

## 6. Cross-Project Residual Risk Priorities

The following themes deserve particular attention across the three architectures.

| Priority | Residual risk theme | Affected project | Reason |
|---|---|---|---|
| 1 | Unencrypted client-to-ALB traffic | Project 02 | HTTP-only public entry point leaves client-to-ALB transport unencrypted |
| 2 | Repository governance and validation enforcement | Project 03 | Branch protection and merge-blocking behavior are unverified |
| 3 | Workload and identity compromise | Projects 01, 02, and 03 | Compromised authorized identities or workloads may misuse legitimate permissions |
| 4 | Insufficient security monitoring and audit review | Projects 01, 02, and 03 | Available logging and workflow evidence do not establish complete operational detection and review |
| 5 | Configuration integrity and unauthorized changes | Projects 01, 02, and 03 | Changes to IAM, infrastructure, or workflows may weaken security boundaries |
| 6 | Sensitive information exposure | Projects 01, 02, and 03 | ExternalId values, database credentials, Terraform state, workflow secrets, and build evidence require appropriate protection |
| 7 | Service availability and recovery | Projects 01, 02, and 03 | Role disruption, Single-AZ database deployment, and pipeline availability or evidence loss may affect operations |

These priorities are qualitative cross-project attention areas. They do not replace the numerical risk scores in the individual threat models.

## 7. Risk Acceptance Requirements

Any residual risk accepted without further mitigation should have:

- A clearly described threat scenario.
- An assigned risk owner.
- A documented business or technical justification.
- Existing compensating controls.
- A recorded residual risk score.
- An approval decision.
- A review date or reassessment trigger.

Unverified controls must not be used as justification for accepting risk.

Risk acceptance should distinguish between a documented and validated control, a partially validated control, and a proposed mitigation that has not yet been implemented.

## 8. Reassessment Triggers

Reassess residual risk whenever:

- IAM users, policies, roles, or trust relationships change.
- VPC routes, security groups, network ACLs, or subnet configurations change.
- EC2 instance roles or administrative access permissions change.
- Database exposure, credentials, availability, or encryption settings change.
- Terraform state-management or infrastructure deployment practices change.
- GitHub Actions workflows, permissions, triggers, or dependencies change.
- Runner configuration or execution environments change.
- New validation evidence changes confidence in an existing control.
- A security incident or significant vulnerability affects an assessed component.

## 9. Conclusion

The three architectures have implemented security controls that reduce several important threats, including restricted cross-account access, network segmentation, private workloads, database protection, and automated CI/CD security checks.

However, meaningful residual risks remain. The most prominent documented concerns include HTTP-only client-to-ALB traffic, unverified repository enforcement, potential workload and identity compromise, incomplete evidence of operational monitoring, Terraform state exposure, and limitations in database availability and pipeline validation.

Residual risk should remain visible until recommended mitigations are implemented and validated. This assessment should be updated as architecture, security controls, and supporting evidence evolve.