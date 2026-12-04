# Project 03 — CI/CD Security Pipeline

## Overview

This project demonstrates a security-focused CI/CD pipeline that integrates automated security checks into the software delivery lifecycle.

The pipeline detects exposed secrets, insecure application code, vulnerable dependencies, infrastructure-as-code misconfigurations, and vulnerable container images before application changes are accepted.

A lightweight Flask application serves as the demonstration workload. The primary focus is security automation, enforcement, validation, and developer experience.

## Objectives

- Detect and block accidentally committed secrets.
- Identify insecure Python coding patterns through custom SAST rules.
- Audit production and development dependencies for known vulnerabilities.
- Scan Terraform configurations against security best practices.
- Build containers using a non-root application user.
- Scan container images for critical vulnerabilities.
- Run automated application tests in CI.
- Document security exceptions and validation evidence.

## Architecture

```text
Developer
   |
   v
Git Commit / Pull Request
   |
   +---- Pre-commit: Gitleaks
   |
   v
GitHub Actions
   |
   +---- Unit Tests (pytest)
   |
   +---- SAST (Semgrep)
   |
   +---- Secret Detection (Gitleaks)
   |
   +---- Dependency Audit (pip-audit)
   |
   +---- Infrastructure Scan (Checkov)
   |
   +---- Container Build and Scan (Docker + Trivy)
   |
   v
Security Checks Pass or Pipeline Fails
   |
   v
Required GitHub Branch Protection Checks
   |
   v
Eligible Changes Can Be Merged
```

The GitHub Actions workflow is located at:

`.github/workflows/cicd-security-pipeline.yml`

It is stored at the central repository root because GitHub discovers Actions workflows from the repository-level `.github/workflows/` directory.

## Technology Stack

| Area | Technology |
|---|---|
| Application | Python, Flask |
| Unit Testing | pytest |
| Secret Detection | Gitleaks |
| Pre-commit Enforcement | pre-commit |
| Static Application Security Testing | Semgrep |
| Dependency Vulnerability Auditing | pip-audit |
| Infrastructure-as-Code Scanning | Checkov |
| Infrastructure Definition | Terraform |
| Containerization | Docker |
| Container Vulnerability Scanning | Trivy |
| CI/CD | GitHub Actions |
| Automation | PowerShell and Python |

## Security Controls

### 1. Secret Detection — Gitleaks

Gitleaks scans the Project 03 directory using `.gitleaks.toml`.

A pre-commit hook executes the scan before a local commit is accepted. GitHub Actions independently scans the project directory.

A synthetic API-key-like value was temporarily introduced to validate detection. Gitleaks successfully detected the test secret and returned a failing exit code. The test file was removed afterward.

### 2. Static Application Security Testing — Semgrep

Semgrep runs three custom Python security rules:

- Flask debug mode enabled in deployed application code.
- Subprocess execution using `shell=True`.
- Unsafe deserialization using `pickle.load` or `pickle.loads`.

These rules use blocking severity (`ERROR`).

A synthetic vulnerable Python file triggered all three rules, and the blocking-mode scan returned a non-zero exit code.

### 3. Dependency Security — pip-audit

pip-audit checks pinned dependencies in:

- `requirements.txt`
- `requirements-dev.txt`

The development dependency file includes the production requirements. Auditing `requirements-dev.txt` therefore covers both application and development dependencies.

Both local audits completed with no known vulnerabilities found.

### 4. Infrastructure-as-Code Security — Checkov

Checkov scans Terraform configurations for security misconfigurations.

Final local validation results:

- 63 passed checks.
- 0 failed checks.
- 9 skipped checks.
- 0 parsing errors.
- 15 resources evaluated.

The skipped checks are documented in `policies/exceptions/README.md`, including their rationale, compensating controls, and review information.

### 5. Container Security — Docker and Trivy

The Dockerfile:

- Uses a slim Python base image.
- Creates a dedicated application user.
- Runs the application as non-root user `appuser`.
- Defines a container health check.
- Uses `.dockerignore` to exclude development files and sensitive file patterns.

The GitHub Actions container job verifies the non-root configuration, builds the image, and uses Trivy to block images with detected Critical vulnerabilities.

**Local limitation:** Docker Engine was unavailable in the local Windows environment. Therefore, local image-build and image-scan success are not claimed. These checks require successful execution on the GitHub-hosted runner.

### 6. Application Security and Testing

The Flask demonstration application provides:

- A homepage endpoint.
- A health endpoint.
- Security response headers, including Content-Security-Policy, X-Frame-Options, X-Content-Type-Options, and Referrer-Policy.

The pytest suite validates application endpoints and security headers.

## CI/CD Enforcement

The GitHub Actions workflow contains five independent jobs:

1. Unit Tests and Semgrep SAST.
2. Gitleaks Secret Detection.
3. Python Dependency Vulnerability Audit.
4. Checkov Infrastructure-as-Code Scan.
5. Docker Build and Trivy Image Scan.

Workflow security features:

- Push and pull-request triggers targeting `main`.
- Path filtering for Project 03 and the workflow file.
- Manual execution through `workflow_dispatch`.
- Read-only `contents: read` permissions.
- External GitHub Actions pinned to full commit SHAs.
- Concurrency cancellation to avoid unnecessary duplicate runs.

A failed security command causes its corresponding job to fail.

To enforce these checks as merge requirements, configure the corresponding GitHub Actions status checks as required checks in the `main` branch ruleset. A failed workflow alone does not prevent merging unless the repository's branch protection or ruleset requires the checks.

## Local Validation Results

| Validation | Result |
|---|---|
| Flask unit tests | 3 passed |
| Gitleaks clean directory scan | Passed |
| Gitleaks synthetic secret detection | Detected and blocked |
| Semgrep clean application scan | 0 findings |
| Semgrep synthetic vulnerability test | 3 rules detected |
| Semgrep configuration validation | Passed |
| pip-audit production dependencies | No known vulnerabilities |
| pip-audit development dependencies | No known vulnerabilities |
| Checkov final Terraform scan | 63 passed, 0 failed, 9 skipped |
| Terraform formatting | Passed |
| Terraform validation | Passed |
| GitHub Actions YAML and structural validation | Passed |
| Local Docker image build and Trivy scan | Not run; Docker Engine unavailable |

These results describe completed local validations. Hosted GitHub Actions execution and merge-blocking behavior must still be verified before the project is considered fully complete.

## Terraform Deployment and Cost

Terraform is included to demonstrate secure infrastructure-as-code scanning.

The configuration was initialized without a backend and validated locally. No `terraform apply` was performed.

This project does not require AWS resource deployment to demonstrate its CI/CD security controls. No AWS infrastructure deployment cost was incurred during the described validation.

## Repository Structure

```text
03-CICD-Security-Pipeline/
├── .dockerignore
├── .gitleaks.toml
├── .pre-commit-config.yaml
├── .semgrepignore
├── app/
├── docs/
├── evidence/
│   ├── cli/
│   └── screenshots/
├── policies/
│   ├── checkov-config/
│   ├── exceptions/
│   └── semgrep-rules/
├── reports/
├── scripts/
├── terraform/
├── tests/
├── Dockerfile
├── requirements.txt
├── requirements-dev.txt
└── README.md
```

The GitHub Actions workflow is maintained separately at the central repository root.

## Limitations and Future Improvements

- Execute and verify the complete GitHub Actions workflow on a hosted runner.
- Confirm Docker image build and Trivy results in GitHub Actions.
- Configure required status checks in the `main` branch ruleset.
- Demonstrate that a deliberately vulnerable pull request is blocked from merging.
- Capture final CLI output and GitHub Actions screenshots.
- Review documented Checkov exceptions periodically and remove them when no longer needed.

## Security Notes

- Never commit real API keys, passwords, access tokens, private keys, or AWS credentials.
- Synthetic secret values are for detection testing only.
- Do not run `terraform apply` as part of this demonstration.
- Review security exceptions before adapting this configuration to production.
- Pin and periodically review third-party GitHub Actions and security tooling versions.

## Project Status

Core application development, local security-tool validation, Terraform validation, and workflow static validation are complete.

Final hosted CI execution, branch protection verification, evidence collection, documentation review, and publication remain outstanding.