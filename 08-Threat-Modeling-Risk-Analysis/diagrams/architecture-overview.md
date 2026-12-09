# Project 08 - Threat Modeling Architecture Overview

## 1. Purpose

This document provides a consolidated view of the three AWS architectures assessed in Project 08:

- Project 01 - IAM Cross-Account Access
- Project 02 - VPC Infrastructure as Code
- Project 03 - CI/CD Security Pipeline

The purpose is to identify major system components, trust boundaries, security dependencies, and the relationships between the three assessed architectures.

Projects 04–07 provide supporting security context where relevant but are not reimplemented or reassessed as separate architectures in this document.

Project 11 - Web Application Security remains a separate portfolio project and is outside the scope of this assessment.

## 2. Architecture Scope

| Project | Architecture | Main security objective |
|---|---|---|
| Project 01 | IAM Cross-Account Access | Restrict and audit cross-account AWS access |
| Project 02 | VPC Infrastructure as Code | Protect network boundaries, workloads, and database access |
| Project 03 | CI/CD Security Pipeline | Detect source code, dependency, infrastructure, and container security issues |

These are three separate project architectures. The diagram below presents them together for assessment purposes; it does not imply that they are directly integrated.

## 3. Consolidated Architecture Diagram

```mermaid
flowchart TB
    subgraph P01["Project 01 - IAM Cross-Account Access"]
        direction LR
        SRC["Source AWS Account"]
        USER["Source IAM User"]
        SRC_POLICY["AssumeRole Permission"]
        STS["AWS STS"]
        TARGET["Target AWS Account"]
        ROLE["Cross-Account Audit Role"]
        READONLY["IAM Read-Only Policy"]
        IAM_API["Target IAM Inspection APIs"]

        SRC --> USER
        USER --> SRC_POLICY
        SRC_POLICY -->|"AssumeRole + ExternalId"| STS
        STS --> ROLE
        TARGET --> ROLE
        ROLE --> READONLY
        READONLY --> IAM_API
    end

    subgraph P02["Project 02 - VPC Infrastructure as Code"]
        direction TB
        INTERNET["External Clients"]
        ALB["Internet-Facing ALB"]
        APP["Private EC2 Application Tier"]
        DB["Private RDS PostgreSQL"]
        SSM["Systems Manager Session Manager"]
        FLOW["VPC Flow Logs"]
        TERRAFORM["Terraform Infrastructure Configuration"]

        INTERNET -->|"HTTP :80"| ALB
        ALB -->|"TCP :8080"| APP
        APP -->|"TLS :5432"| DB
        SSM -.-> APP
        APP -.-> FLOW
        TERRAFORM -.-> ALB
        TERRAFORM -.-> APP
        TERRAFORM -.-> DB
    end

    subgraph P03["Project 03 - CI/CD Security Pipeline"]
        direction LR
        DEV["Developer"]
        REPO["GitHub Repository"]
        ACTIONS["GitHub Actions"]
        TEST["Tests + Semgrep"]
        GITLEAKS["Gitleaks"]
        AUDIT["pip-audit"]
        CHECKOV["Checkov"]
        CONTAINER["Docker Build + Trivy"]

        DEV --> REPO
        REPO --> ACTIONS
        ACTIONS --> TEST
        ACTIONS --> GITLEAKS
        ACTIONS --> AUDIT
        ACTIONS --> CHECKOV
        ACTIONS --> CONTAINER
    end
```

**Diagram interpretation:**

- Project 01 uses a source-side permission and target-side trust policy to authorize a temporary cross-account role session.
- Project 02 separates public entry, private application workloads, and private database resources.
- Project 03 runs automated security checks against repository changes and build artifacts.
- The three architectures are assessed independently. No direct integration between their components is implied.

## 4. Consolidated Trust Boundaries

| Boundary ID | Project | Trust boundary | Security concern |
|---|---|---|---|
| TB-01 | Project 01 | Source account identity | Source credential compromise |
| TB-02 | Project 01 | Cross-account STS role assumption | Unauthorized role assumption |
| TB-03 | Project 01 | Target role authorization | Excessive permissions |
| TB-04 | Project 02 | Internet to ALB | Malicious or unencrypted client traffic |
| TB-05 | Project 02 | ALB to private application tier | Unauthorized workload access |
| TB-06 | Project 02 | Application to database | Unauthorized database access |
| TB-07 | Project 02 | Administrative access to EC2 | IAM and session misuse |
| TB-08 | Project 02 | Terraform management boundary | Unauthorized infrastructure changes |
| TB-09 | Project 03 | Developer to GitHub repository | Repository compromise |
| TB-10 | Project 03 | Repository to workflow execution | Malicious workflow modification |
| TB-11 | Project 03 | Workflow to third-party actions | Dependency and action compromise |
| TB-12 | Project 03 | Build and scan outputs | Artifact integrity and evidence protection |

## 5. Shared Security Themes

Although the projects are separate, they share several security themes.

### 5.1 Identity and Access Management

- Project 01 restricts cross-account access through a dedicated role and read-only permissions.
- Project 02 uses IAM permissions and an EC2 instance profile for managed administration.
- Project 03 restricts GitHub Actions workflow permissions to `contents: read`.

### 5.2 Configuration Integrity

- Project 01 depends on correct source permissions and target trust policies.
- Project 02 uses Terraform to define network and infrastructure configuration.
- Project 03 stores workflow configuration in version control and pins actions to full commit SHAs.

### 5.3 Monitoring and Accountability

- Project 01 requires reliable attribution of cross-account role sessions and IAM API activity.
- Project 02 captures VPC Flow Logs in CloudWatch Logs and S3.
- Project 03 records workflow runs, job outcomes, and scan results.

Logging availability should not be confused with active detection or operational response.

### 5.4 Least Privilege

All three projects depend on restricting permissions to the minimum required scope. Permission changes, role trust modifications, and workflow permission changes remain important review points.

## 6. Key Architecture Risks

| Project | Key risk | Current assessment concern |
|---|---|---|
| Project 01 | Source identity compromise | An attacker may use the authorized source identity to request the target role |
| Project 01 | Trust-policy modification | A privileged change may weaken the target role trust relationship |
| Project 02 | Unencrypted public application traffic | The ALB currently accepts HTTP on TCP 80 |
| Project 02 | Application compromise | A compromised workload may access resources available to its instance role or network position |
| Project 02 | Database availability | RDS is deployed Single-AZ |
| Project 03 | Workflow compromise | Malicious workflow changes may bypass intended checks |
| Project 03 | Incomplete merge enforcement | Branch protection and required checks remain unverified |
| Project 03 | Container security validation | Hosted Docker build and Trivy execution are not established by current evidence |

## 7. Assessment Boundaries

This overview does not claim:

- That the three projects are integrated into a single deployed AWS environment.
- That Project 03 deploys applications into Project 02.
- That Project 01 is used as the identity provider for Project 02 or Project 03.
- That all recommended security improvements have been implemented.
- That logging automatically provides alerting or incident response.
- That the architectures are production-certified.

## 8. Conclusion

The three assessed architectures demonstrate distinct cloud security engineering controls: cross-account identity restrictions, segmented AWS networking, and automated software security validation.

Their common security dependencies include identity protection, least privilege, configuration integrity, reliable evidence, and controlled administrative changes.

The individual threat models provide detailed STRIDE analysis. This overview serves as the reference point for the consolidated risk register, attack trees, and threat-to-control mapping.