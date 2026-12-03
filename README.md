# AWS Cloud Security Engineering Portfolio

A hands-on portfolio of AWS cloud security engineering projects focused on identity security, infrastructure protection, threat detection, security automation, and cloud-native security architecture.

The portfolio demonstrates practical implementation, security validation, documentation, and evidence collection using AWS services, AWS CLI, PowerShell, and infrastructure-as-code where appropriate.

## Portfolio Structure

Each project is maintained in its own directory and includes relevant documentation, architecture diagrams, deployment scripts, and validation evidence.

## Projects

| No. | Project | Focus | Status |
|---|---|---|---|
| 01 | [IAM Cross-Account Access](./01-IAM-Cross-Account-Access/) | Cross-account IAM role assumption, trust policies, External ID, least privilege, and authorization testing | Implementation, validation, and evidence completed |
| 02–11 | Additional projects | Cloud security engineering projects | Planned |

## Project Documentation

Each completed project aims to include:

- **README:** Objectives, architecture, implementation, security controls, and validation results.
- **Architecture:** A diagram showing the relevant AWS services and trust boundaries.
- **Scripts:** Deployment, configuration, verification, or cleanup scripts where applicable.
- **CLI evidence:** Sanitized AWS CLI output demonstrating configuration and test results.
- **Screenshots:** Supporting visual evidence from AWS Console and command-line validation.

## Security and Evidence Handling

Security is a core consideration throughout this portfolio.

- No AWS access keys, secret keys, session tokens, passwords, or private keys should be committed.
- External IDs and other sensitive configuration values must be redacted.
- Evidence is reviewed for sensitive information before publication.
- AWS resources are subject to cleanup after project validation and publication.

## Technology

The portfolio uses AWS cloud services and supporting tools, including AWS IAM, AWS Organizations, AWS STS, AWS CLI, PowerShell, Git, and GitHub. Additional technologies vary by project.

## Disclaimer

These projects are independently developed learning and portfolio exercises. They are not production deployments or representations of an employer's infrastructure.