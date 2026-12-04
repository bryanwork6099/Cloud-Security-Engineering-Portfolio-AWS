# Technical Design — CI/CD Security Pipeline

## 1. Introduction

### 1.1 Purpose

This document describes the technical architecture and security design of the CI/CD Security Pipeline.

The solution integrates automated security controls into the software development lifecycle to identify vulnerabilities and prevent insecure changes from progressing through the delivery process.

The pipeline uses independent security jobs so that different categories of security risks can be evaluated concurrently.

### 1.2 Scope

The project covers:

- Application unit testing.
- Secret detection.
- Static application security testing (SAST).
- Software dependency vulnerability auditing.
- Infrastructure-as-code security scanning.
- Container build security and vulnerability scanning.
- GitHub Actions workflow enforcement.
- Local pre-commit security checks.
- Security evidence and exception documentation.

The project is designed as a portfolio demonstration. It does not deploy the Terraform infrastructure into AWS.

---

## 2. System Architecture

### 2.1 High-Level Architecture

```text
                 Developer Workstation
                         |
                         |
                 Source Code Changes
                         |
                         v
                  Git Commit / PR
                         |
              +----------+----------+
              |                     |
              v                     v
       Pre-commit Hook         GitHub Repository
          Gitleaks                    |
                                      v
                              GitHub Actions
                                      |
              +-----------------------+-----------------------+
              |           |           |           |           |
              v           v           v           v           v
           Tests       Secrets      SAST     Dependencies     IaC
          pytest      Gitleaks    Semgrep    pip-audit      Checkov
              |           |           |           |           |
              +-----------+-----------+-----------+-----------+
                                      |
                                      v
                               Container Job
                                      |
                              Docker Image Build
                                      |
                                      v
                                  Trivy
                                      |
                                      v
                             Pipeline Result
                                      |
                                      v
                         Required Branch Checks
                                      |
                                      v
                              Merge Eligibility
```

### 2.2 Components

| Component | Responsibility |
|---|---|
| Git | Source code version control |
| Pre-commit | Local commit-time security enforcement |
| Gitleaks | Detect exposed credentials and secrets |
| pytest | Validate application functionality |
| Semgrep | Detect insecure application coding patterns |
| pip-audit | Identify known Python dependency vulnerabilities |
| Checkov | Evaluate Terraform security configuration |
| Docker | Build the application container |
| Trivy | Scan container image vulnerabilities |
| GitHub Actions | Orchestrate automated security jobs |
| Terraform | Define example cloud infrastructure securely |

### 2.3 Repository Layout

The project is maintained as a subdirectory of the central AWS Cloud Security Engineering Portfolio repository.

The GitHub Actions workflow is located at the repository root:

`.github/workflows/cicd-security-pipeline.yml`

This location is required for GitHub Actions to automatically discover the workflow.

The application, Terraform configuration, security policies, reports, and evidence are maintained under:

`03-CICD-Security-Pipeline/`

---

## 3. CI/CD Workflow Design

### 3.1 Trigger Conditions

The workflow supports three execution mechanisms:

| Trigger | Purpose |
|---|---|
| Push to main | Validate changes pushed to the main branch |
| Pull request to main | Validate proposed changes before merging |
| workflow_dispatch | Allow manual execution |

Path filters restrict automatic execution to changes affecting:

- `03-CICD-Security-Pipeline/**`
- `.github/workflows/cicd-security-pipeline.yml`

### 3.2 Workflow Jobs

The workflow contains five independent jobs.

#### Job 1 — Unit Tests and Semgrep SAST

**Purpose:** Validate application functionality and identify insecure Python code.

Execution sequence:

1. Check out the repository.
2. Set up Python 3.12.
3. Install development dependencies.
4. Run pytest.
5. Install the pinned Semgrep version.
6. Execute custom security rules.

Blocking conditions:

- Any failed unit test.
- Any Semgrep finding reported in blocking mode.

Semgrep uses the project-specific configuration:

`policies/semgrep-rules/python-security.yml`

The command includes `--project-root` so that the project's `.semgrepignore` configuration is applied.

#### Job 2 — Gitleaks Secret Detection

**Purpose:** Prevent credentials and secrets from entering the repository.

Execution sequence:

1. Check out the repository.
2. Set up Go.
3. Install the pinned Gitleaks version.
4. Scan the Project 03 directory.

Configuration:

`.gitleaks.toml`

The local pre-commit hook provides an additional security layer before changes are committed.

Blocking condition:

- Any secret detected by Gitleaks.

The CI scan is independent of the local pre-commit hook. This ensures that a developer cannot bypass the local hook and silently introduce a secret through a remote push or pull request.

#### Job 3 — Python Dependency Vulnerability Audit

**Purpose:** Identify dependencies with publicly known security vulnerabilities.

Tool:

`pip-audit`

Dependency input:

`requirements-dev.txt`

This file includes `requirements.txt`, so the audit covers both production and development dependencies.

Blocking condition:

- A vulnerability or audit execution failure that causes pip-audit to return a non-zero exit code.

Dependencies are pinned to specific versions to improve reproducibility.

#### Job 4 — Checkov Infrastructure-as-Code Scan

**Purpose:** Identify insecure Terraform configurations before infrastructure deployment.

Tool:

`Checkov`

Configuration:

`policies/checkov-config/checkov.yaml`

Target:

`terraform/`

The scan evaluates security controls such as:

- S3 public access restrictions.
- Encryption configuration.
- Secure transport enforcement.
- Bucket versioning.
- Logging.
- KMS configuration.
- Resource security settings.

Blocking condition:

- A failed Checkov policy check.

Approved exceptions are documented in:

`policies/exceptions/README.md`

Exceptions are not intended to suppress findings without justification. Each documented exception includes its rationale, risk, compensating controls, and review information.

#### Job 5 — Docker Build and Trivy Image Scan

**Purpose:** Validate container configuration and identify vulnerabilities in the built image.

Execution sequence:

1. Check out the repository.
2. Verify that the Dockerfile specifies the non-root application user.
3. Build the application image.
4. Scan the image with Trivy.

The container job evaluates Critical vulnerabilities in operating-system packages and application libraries.

Configuration includes:

- `scan-type: image`
- `vuln-type: os,library`
- `severity: CRITICAL`
- `exit-code: '1'`
- `ignore-unfixed: true`

Blocking conditions:

- Missing non-root user configuration.
- Docker image build failure.
- Critical vulnerability findings detected by Trivy.

The local environment did not have a running Docker Engine. Consequently, the hosted CI runner is responsible for the actual image-build and Trivy validation.

---

## 4. Security Policy Design

### 4.1 Blocking Versus Warning

The pipeline uses a blocking approach for the defined security gates.

| Control | Blocking behavior |
|---|---|
| Unit tests | Failed tests fail the job |
| Gitleaks | Detected secrets fail the job |
| Semgrep | Blocking findings fail the job |
| pip-audit | Vulnerability findings fail the job |
| Checkov | Failed checks fail the job |
| Docker build | Build errors fail the job |
| Trivy | Critical vulnerability findings fail the job |

Warnings and exceptions should not be confused with successful security validation.

For example, Checkov exceptions are documented and reviewed separately rather than treated as evidence that the underlying control is unnecessary.

### 4.2 Security Exceptions

Security exceptions should be:

- Explicitly documented.
- Supported by a technical rationale.
- Associated with identified risks.
- Protected by compensating controls where possible.
- Assigned an owner.
- Reviewed periodically.
- Removed when the original reason no longer applies.

The current portfolio exceptions are documented in `policies/exceptions/README.md`.

They are self-reviewed portfolio demonstration decisions, not formal production security approvals.

### 4.3 False Positive Management

False positives should be handled carefully.

Recommended process:

1. Review the finding and affected resource or source-code location.
2. Determine whether the finding represents a genuine security risk.
3. Validate the behavior independently.
4. Document the justification if an exception is necessary.
5. Apply the narrowest possible exclusion.
6. Assign an owner and review date.
7. Retest the affected control.

Broad exclusions should be avoided because they can hide future security issues.

---

## 5. Application Security Design

### 5.1 Flask Application

The demonstration application is intentionally small.

Endpoints:

| Endpoint | Function |
|---|---|
| `/` | Returns application information |
| `/health` | Returns application health status |

The application includes security response headers:

| Header | Purpose |
|---|---|
| X-Content-Type-Options | Reduces MIME-type sniffing risks |
| X-Frame-Options | Restricts framing to reduce clickjacking risks |
| Referrer-Policy | Limits referrer information |
| Content-Security-Policy | Restricts permitted content sources |

### 5.2 Unit Testing

pytest validates:

- Homepage response.
- Health endpoint response.
- Expected application data.
- Security response headers.

The current local test suite contains three tests.

### 5.3 Custom Semgrep Rules

The custom rules detect:

| Rule | Security concern |
|---|---|
| `cicd.flask.debug-mode` | Flask debug mode exposure |
| `cicd.python.subprocess-shell-true` | Potential command injection |
| `cicd.python.unsafe-pickle` | Unsafe deserialization |

Synthetic vulnerable code was used to verify that all three rules trigger.

The synthetic test code was not retained in the production application.

---

## 6. Infrastructure Security Design

### 6.1 Terraform Configuration

Terraform defines example secure artifact-storage infrastructure.

The design includes:

- S3 artifact storage.
- S3 access logging.
- KMS encryption.
- S3 versioning.
- Public access blocking.
- Secure transport policies.
- Lifecycle configuration.
- Restricted bucket access policies.

### 6.2 Deployment Restrictions

The Terraform configuration was initialized using a local backend-disabled initialization process and validated locally.

The following operations were performed:

- Terraform formatting.
- Terraform initialization with backend disabled.
- Terraform validation.
- Checkov security scanning.

No `terraform apply` operation was performed.

No AWS resources were deployed as part of this project validation.

---

## 7. Container Security Design

### 7.1 Dockerfile Security

The container uses a slim Python base image.

Security measures include:

- Dedicated non-root user.
- Minimal runtime dependencies.
- Disabled Python bytecode generation.
- Unbuffered Python output.
- Health check configuration.
- Exclusion of development files through `.dockerignore`.

### 7.2 Trivy Policy

Trivy scans the built container image for:

- Operating-system package vulnerabilities.
- Application-library vulnerabilities.

Critical findings cause the container security job to fail.

Unfixed vulnerabilities are excluded from the blocking scan using `ignore-unfixed: true`. This is a deliberate policy decision and does not establish that excluded vulnerabilities are harmless.

---

## 8. GitHub Actions Security

### 8.1 Permissions

Workflow permissions are restricted to:

`contents: read`

This minimizes the privileges available to workflow jobs.

No AWS credentials or deployment permissions are required by this demonstration pipeline.

### 8.2 Action Pinning

External GitHub Actions are pinned to full commit SHAs rather than mutable version tags.

This improves supply-chain integrity by ensuring the workflow references specific action revisions.

The action versions should still be reviewed periodically for security updates.

### 8.3 Concurrency

The workflow uses concurrency cancellation to prevent unnecessary duplicate executions for the same workflow reference.

### 8.4 Merge Enforcement

GitHub Actions job failures provide security feedback, but they do not automatically guarantee merge blocking.

To enforce the policy:

1. Open the central GitHub repository.
2. Navigate to repository Settings.
3. Open Rules or Branch protection rules.
4. Configure a ruleset targeting `main`.
5. Require pull requests where appropriate.
6. Require the five CI job status checks.
7. Save the ruleset.
8. Test with a deliberately failing pull request.

The merge-blocking behavior must be verified after configuration.

---

## 9. Threat Model

| Threat | Security Control | Expected Outcome |
|---|---|---|
| Accidental credential exposure | Gitleaks and pre-commit | Secret-containing changes are blocked |
| Insecure application code | Semgrep | Defined vulnerable patterns are detected |
| Vulnerable dependencies | pip-audit | Known dependency vulnerabilities fail the job |
| Terraform misconfiguration | Checkov | Failed security policies block progression |
| Container vulnerabilities | Trivy | Critical findings fail the container job |
| Application regressions | pytest | Failed unit tests stop the pipeline |
| Excessive workflow privileges | Restricted GitHub Actions permissions | Reduced workflow access |
| Unreviewed security exceptions | Exception documentation | Exceptions remain visible and reviewable |
| Bypassed local controls | Independent CI scans | Remote validation remains enforced |

### 9.1 Out of Scope

This portfolio implementation does not claim to provide:

- Complete runtime application protection.
- Dynamic application security testing.
- Software bill of materials signing or image signing.
- Production-grade artifact provenance and attestation.
- Formal security exception approval workflows.
- Multi-account AWS deployment security.
- Production disaster recovery or cross-region artifact replication.

These are potential future enhancements.

---

## 10. Validation and Acceptance Criteria

The following local validation results have been recorded:

| Validation | Result |
|---|---|
| pytest | 3 passed |
| Gitleaks clean scan | Passed |
| Gitleaks synthetic secret test | Detected and blocked |
| Semgrep clean scan | 0 findings |
| Semgrep synthetic vulnerability test | 3 rules detected |
| Semgrep configuration | Valid |
| pip-audit production dependencies | No known vulnerabilities |
| pip-audit development dependencies | No known vulnerabilities |
| Checkov | 63 passed, 0 failed, 9 skipped |
| Terraform formatting | Passed |
| Terraform validation | Passed |
| GitHub Actions static validation | Passed |

Remaining acceptance criteria:

- Hosted GitHub Actions execution succeeds.
- Docker image builds on the hosted runner.
- Trivy scan completes successfully.
- Required branch checks are configured.
- A failing security test is demonstrated to block merging.
- CLI and screenshot evidence is collected.
- Project documentation is reviewed and published.

---

## 11. Operational Recommendations

For practical use in a production engineering environment:

1. Keep application and development dependencies pinned.
2. Review dependency vulnerability findings regularly.
3. Update scanning tools and security policies periodically.
4. Use narrow and documented exceptions.
5. Protect the main branch with required CI checks.
6. Restrict GitHub Actions permissions.
7. Avoid exposing credentials in logs and artifacts.
8. Preserve security scan results for audit purposes.
9. Review container base images regularly.
10. Treat CI/CD configuration as security-sensitive code.

---

## 12. Conclusion

This project demonstrates how multiple security controls can be integrated into a CI/CD pipeline to identify and block common software delivery risks.

The implementation combines local developer controls, automated GitHub Actions jobs, application testing, dependency auditing, infrastructure security scanning, and container vulnerability assessment.

The design provides a foundation for expanding security automation across a larger cloud engineering environment.

**Project completion remains subject to successful hosted CI execution, branch protection verification, final evidence collection, and publication.**