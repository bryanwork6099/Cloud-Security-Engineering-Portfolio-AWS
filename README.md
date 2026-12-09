# AWS Cloud Security Engineering Portfolio

A hands-on portfolio of AWS cloud security engineering projects focused on identity security, infrastructure protection, threat detection, security automation, and cloud-native security architecture.

The portfolio demonstrates practical implementation, security validation, technical documentation, and evidence collection using AWS services, AWS CLI, PowerShell, Terraform, Python, and other infrastructure-as-code and security tools.

## Portfolio Structure

Each project is maintained in its own directory and includes relevant documentation, architecture diagrams, deployment or configuration code, and validation evidence where applicable.

Projects are developed and published incrementally. Each project is completed, validated, documented, and published before work begins on the next.

## Projects

| No. | Project | Focus | Status |
|---|---|---|---|
| 01 | [IAM Cross-Account Access](./01-IAM-Cross-Account-Access/) | Secure cross-account IAM access using role assumption, trust policies, External ID, and least-privilege permissions. | Completed and published |
| 02 | [VPC Infrastructure as Code](./02-VPC-Infrastructure-as-Code/) | Segmented AWS network architecture using Terraform, private workloads, security groups, network ACLs, RDS, and centralized VPC Flow Logs. | Completed and published |
| 03 | [CI/CD Security Pipeline](./03-CICD-Security-Pipeline/) | Secure build and deployment workflows, automated security scanning, and pipeline protection. | Completed and published |
| 04 | [Cloud Security Audit](./04-Cloud-Security-Audit/) | AWS configuration assessment, security posture review, Prowler findings, and independent CLI validation. | Completed and published |
| 05 | [Centralized Logging](./05-Centralized-Logging/) | Centralized collection, retention, integrity, and monitoring of AWS security logs using a cross-account archive architecture. | Completed and published |
| 06 | [Break-Glass Access](./06-Break-Glass-Access/) | MFA-protected emergency role assumption, controlled privilege escalation, CloudTrail auditing, CloudWatch security alarms, and SNS notifications. | Completed and published |
| 07 | [Secrets Management](./07-Secrets-Management/) | Secure application secret storage, customer-managed KMS encryption, least-privilege access, automated rotation, and credential hygiene. | Completed and published |
| 08 | [Threat Modeling and Risk Analysis](./08-Threat-Modeling-Risk-Analysis/) | STRIDE-based cloud threat modeling, attack trees, trust boundaries, likelihood-impact risk assessment, residual risk analysis, and mitigation strategies across IAM, VPC, and CI/CD architectures. | Completed and published |
| 09 | Cloud Threat Detection and Incident Response | Threat detection, alerting, investigation, and incident response automation. | Planned |
| 10 | Data Protection and Encryption | Data security, encryption at rest and in transit, and key management. | Planned |
| 11 | Web Application Security | Web application protection, AWS WAF, attack mitigation, and security monitoring. | Planned |

## Project Documentation and Evidence

Completed projects include relevant materials based on their objectives and architecture:

- **README:** Project objectives, architecture, implementation, security controls, validation results, and limitations.
- **Architecture:** Diagrams showing AWS services, network flows, and trust boundaries.
- **Infrastructure as Code:** Terraform configurations and reusable modules where appropriate.
- **Scripts:** Deployment, configuration, verification, and cleanup scripts where applicable.
- **CLI Evidence:** Sanitized AWS CLI output demonstrating resource configurations and validation results.
- **Screenshots:** Optional supporting visual evidence from the AWS Console or command-line tools.
- **Security Documentation:** Threat models, implementation decisions, cost considerations, and operational guidance.

CLI evidence and automated validation are used where they provide reliable, reproducible proof of implementation. Screenshots are supplementary and are not required for every project.

## Security and Evidence Handling

Security is a core consideration throughout this portfolio.

- No AWS access keys, secret keys, session tokens, passwords, or private keys are committed.
- Account identifiers, IAM identities, resource identifiers, IP addresses, DNS names, and sensitive configuration values are redacted from published evidence where appropriate.
- Terraform state files, execution plans, local variable files, and temporary request payloads are excluded from version control.
- Source code and evidence are reviewed for exposed secrets before publication.
- AWS resources are designed and configured with consideration for least privilege, network segmentation, encryption, logging, and monitoring.
- Resource costs and cleanup implications are documented for projects that use billable AWS services.
- Raw assessment reports and sensitive local configuration files are excluded from public repositories.
- Demonstration credentials and synthetic data are used where appropriate to avoid exposing real application or account credentials.

## Technology

The portfolio uses AWS cloud services and supporting tools, including:

- **AWS:** IAM, AWS Organizations, STS, VPC, EC2, RDS, S3, AWS KMS, Secrets Manager, Lambda, CloudWatch, CloudTrail, AWS WAF, and other services as required.
- **Infrastructure as Code:** Terraform.
- **Automation and validation:** AWS CLI, PowerShell, and Python.
- **Security tooling:** Prowler, Gitleaks, Trivy, and other project-specific security scanners.
- **Version control:** Git and GitHub.

Technologies vary depending on each project's objectives and architecture.

## Disclaimer

These projects are independently developed learning and portfolio exercises. They demonstrate hands-on technical implementation and security engineering practices. They are not production deployments, certifications of compliance, or representations of an employer's infrastructure.
