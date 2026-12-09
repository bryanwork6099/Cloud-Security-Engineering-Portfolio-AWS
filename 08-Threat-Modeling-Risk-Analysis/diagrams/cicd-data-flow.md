# Project 03 - CI/CD Data Flow and Trust Boundaries

## 1. Purpose

This document describes the data flows, execution stages, and trust boundaries in Project 03 - CI/CD Security Pipeline.

It supports the Project 03 STRIDE threat model by identifying how repository changes enter the pipeline, how GitHub Actions executes security checks, and how workflow results are recorded.

The documented pipeline performs security validation but does not include an AWS deployment stage.

## 2. Architecture Summary

The pipeline consists of:

- A GitHub repository containing application source code and workflow configuration.
- Workflow triggers for pushes to `main`, pull requests targeting `main`, and manual execution.
- GitHub Actions workflow execution.
- A test and static analysis job using pytest and Semgrep.
- A secret-scanning job using Gitleaks.
- A dependency-audit job using pip-audit.
- An infrastructure-scanning job using Checkov.
- A container-security job containing Docker build, non-root verification, and Trivy scanning steps.
- Workflow logs and job results.

The workflow uses global `contents: read` permissions, concurrency controls, and third-party actions pinned to full commit SHAs.

## 3. CI/CD Data Flow Diagram

```mermaid
flowchart TD
    DEV["Developer"]
    REPO["GitHub Repository"]
    TRIGGER["Workflow Trigger<br/>Push / Pull Request / Manual"]
    ACTIONS["GitHub Actions"]

    subgraph JOBS["Security Validation Jobs"]
        direction TB
        TEST["Test and SAST<br/>pytest + Semgrep"]
        SECRET["Secret Scanning<br/>Gitleaks"]
        DEP["Dependency Audit<br/>pip-audit"]
        INFRA["Infrastructure Scanning<br/>Checkov"]
        CONTAINER["Container Security<br/>Docker Build + Non-root Check + Trivy"]
    end

    RESULTS["Workflow Results and Logs"]
    MERGE["Repository Merge Controls"]
    EVIDENCE["Security Evidence and Scan Results"]

    DEV --> REPO
    REPO --> TRIGGER
    TRIGGER --> ACTIONS

    ACTIONS --> TEST
    ACTIONS --> SECRET
    ACTIONS --> DEP
    ACTIONS --> INFRA
    ACTIONS --> CONTAINER

    TEST --> RESULTS
    SECRET --> RESULTS
    DEP --> RESULTS
    INFRA --> RESULTS
    CONTAINER --> RESULTS

    RESULTS --> MERGE
    RESULTS --> EVIDENCE
```

**Diagram notes:**

- The diagram represents the workflow's intended execution structure.
- Hosted execution of all jobs has not been established by the supplied evidence.
- Branch protection and required status checks are not verified.
- The merge-control relationship represents the intended enforcement point, not a confirmed active configuration.
- No AWS deployment stage or production release is represented.

## 4. Workflow Triggers

| Trigger | Description | Security consideration |
|---|---|---|
| Push to `main` | Starts the workflow after a push to the main branch | Protect main-branch write permissions |
| Pull request to `main` | Starts validation for changes targeting main | Review pull-request source and workflow changes |
| Manual dispatch | Allows an authorized user to start a workflow manually | Restrict repository and workflow access |

The workflow uses path filters for relevant project and workflow files where configured.

## 5. Trust Boundaries

| Boundary ID | Boundary | Protected resource | Main threat |
|---|---|---|---|
| TB-CICD-01 | Developer to GitHub repository | Source code and repository settings | Account compromise |
| TB-CICD-02 | Repository to workflow execution | Workflow configuration | Malicious workflow modification |
| TB-CICD-03 | GitHub Actions to runner environment | Runner execution context | Malicious code execution |
| TB-CICD-04 | Workflow to third-party actions | Action dependencies | Compromised action |
| TB-CICD-05 | Runner to package registries | Downloaded dependencies | Malicious or vulnerable package |
| TB-CICD-06 | Container build to scan stage | Container image | Vulnerable image or unsafe configuration |
| TB-CICD-07 | Workflow results to merge controls | Validation outcomes | Bypassed or non-mandatory checks |
| TB-CICD-08 | Workflow logs to evidence storage | Scan results and execution history | Evidence loss or disclosure |

## 6. Security Controls by Pipeline Stage

| Pipeline stage | Tool or mechanism | Security purpose | Evidence status |
|---|---|---|---|
| Workflow permissions | GitHub Actions `contents: read` | Restrict workflow token permissions | Documented |
| Action dependency integrity | Full commit SHA pinning | Reduce unexpected third-party action changes | Documented |
| Concurrency | Workflow concurrency cancellation | Avoid unnecessary superseded runs | Documented |
| Application tests | pytest | Validate expected application behavior | Three local tests passed |
| Static analysis | Semgrep | Identify insecure application patterns | Synthetic vulnerability cases detected locally |
| Secret scanning | Gitleaks | Identify exposed credentials and secret patterns | Synthetic secret detected locally |
| Dependency auditing | pip-audit | Identify known Python dependency vulnerabilities | No known vulnerabilities reported locally |
| Infrastructure scanning | Checkov | Identify infrastructure configuration risks | 63 passed, 0 failed, 9 skipped, 0 parse errors |
| Container build | Docker | Build the application image | Hosted execution not established |
| Runtime user check | Non-root verification | Identify root execution configuration | Hosted execution not established |
| Image scanning | Trivy | Identify container image vulnerabilities | Hosted execution not established |
| Merge enforcement | Branch protection and required checks | Prevent merging when mandatory checks fail | Unverified |

## 7. Data and Information Handled

| Data type | Source | Destination | Security concern |
|---|---|---|---|
| Application source code | GitHub repository | GitHub Actions runner | Unauthorized disclosure or modification |
| Workflow configuration | Repository workflow files | GitHub Actions | Malicious workflow changes |
| Python dependencies | Package registries | Runner environment | Vulnerable or malicious packages |
| Container base images | Container registries | Docker build process | Image vulnerabilities and provenance |
| Workflow token | GitHub Actions | Workflow execution | Excessive permissions or exposure |
| Scan results | Security jobs | Workflow logs and evidence | Unauthorized disclosure or missing records |
| Build artifacts | Container build job | Container scan stage | Image tampering or vulnerability |

The documented workflow does not use AWS credentials or deploy to AWS. Future cloud deployment integration would introduce additional trust boundaries and require a separate assessment.

## 8. Threat Scenarios by Data Flow

| Flow ID | Data flow | Potential threat | Related threat ID |
|---|---|---|---|
| DF-CICD-01 | Developer to repository | Account compromise or unauthorized source changes | CICD-01 |
| DF-CICD-02 | Repository to workflow | Malicious workflow modification | CICD-02 |
| DF-CICD-03 | Workflow to third-party actions | Compromised action execution | CICD-03 |
| DF-CICD-04 | Workflow to runner | Token exposure or malicious execution | CICD-04, CICD-09 |
| DF-CICD-05 | Runner to package registries | Vulnerable or malicious dependencies | CICD-05 |
| DF-CICD-06 | Source code and logs through scanning jobs | Secret exposure | CICD-06 |
| DF-CICD-07 | Security job results to merge controls | Failed or skipped checks not enforced | CICD-07 |
| DF-CICD-08 | Docker build to Trivy scan | Vulnerable or unsafe container image | CICD-08 |
| DF-CICD-09 | Workflow logs and evidence | Loss of audit information or availability | CICD-10 |

## 9. Key Security Considerations

### 9.1 Repository and Workflow Protection

Repository access and workflow modification permissions are critical because workflow files define which commands execute in the runner environment.

Changes to workflow definitions should be reviewed and protected.

### 9.2 Runner and Token Protection

Workflow tokens should have the minimum permissions required for each job. Secrets should not be exposed through command output, logs, or unnecessary environment variables.

### 9.3 Dependency and Action Integrity

Third-party actions and application dependencies introduce external trust relationships. SHA pinning and dependency auditing reduce specific risks but do not guarantee that every dependency is safe.

### 9.4 Merge Enforcement

A workflow provides security validation only when the intended checks execute reliably and are enforced by repository merge controls.

Branch protection and required status checks must be configured and verified before they can be treated as effective controls.

### 9.5 Container Validation

The workflow includes container build and vulnerability scanning steps. These controls require successful hosted execution and review of their results before they can be considered validated.

## 10. Important Limitations

- Hosted GitHub Actions execution has not been established by the supplied evidence.
- Docker build and Trivy results have not been validated locally because Docker Engine was unavailable.
- Branch protection and required status-check enforcement remain unverified.
- The pipeline does not include an AWS deployment stage.
- No AWS OIDC role assumption or deployment credentials are configured in the documented workflow.
- Workflow logs do not automatically establish long-term evidence retention or incident response.

## 11. Conclusion

The CI/CD architecture applies multiple security validation stages to application code, dependencies, infrastructure configuration, and container images.

Its effectiveness depends on protecting repository access, maintaining workflow integrity, minimizing runner permissions, validating external dependencies, and enforcing required checks before merging.

The highest-priority follow-up is to verify hosted workflow execution, confirm container build and scanning results, and establish branch protection with mandatory security checks.

This document should be reviewed whenever workflow triggers, job permissions, third-party actions, dependencies, runner configuration, or merge controls change.