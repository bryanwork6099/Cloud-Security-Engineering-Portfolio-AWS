# Security Controls Matrix — CI/CD Security Pipeline

## 1. Purpose

This document maps the security controls implemented in Project 03 to the threats they address, the tools enforcing them, their expected behavior, and the available validation evidence.

The objective is to demonstrate how security requirements are translated into automated CI/CD enforcement.

## 2. Security Controls Summary

| ID | Security Domain | Control | Tool | Enforcement |
|---|---|---|---|---|
| SEC-01 | Secret Management | Detect exposed credentials | Gitleaks | Block |
| SEC-02 | Developer Security | Scan before local commit | pre-commit + Gitleaks | Block |
| SEC-03 | Application Security | Detect insecure Python patterns | Semgrep | Block |
| SEC-04 | Application Quality | Validate application behavior | pytest | Block |
| SEC-05 | Supply Chain Security | Audit Python dependencies | pip-audit | Block |
| SEC-06 | Infrastructure Security | Scan Terraform configuration | Checkov | Block |
| SEC-07 | Container Security | Enforce non-root container user | Dockerfile validation | Block |
| SEC-08 | Container Security | Detect critical image vulnerabilities | Trivy | Block |
| SEC-09 | CI/CD Security | Restrict workflow permissions | GitHub Actions | Enforce |
| SEC-10 | CI/CD Security | Pin third-party actions | GitHub Actions SHA pinning | Enforce |
| SEC-11 | Governance | Document and review exceptions | Exception register | Review |
| SEC-12 | Change Management | Require security checks before merge | GitHub branch ruleset | Pending verification |

## 3. Detailed Control Definitions

### SEC-01 — Secret Detection

**Threat:** Developers accidentally commit API keys, passwords, access tokens, or other credentials.

**Implementation:**
- Gitleaks scans the Project 03 directory.
- `.gitleaks.toml` configures default detection rules and excludes generated Python environments and caches.
- GitHub Actions independently scans the project directory.

**Enforcement:** Any detected secret causes the scan to fail.

**Validation evidence:**
- Clean directory scan completed successfully.
- Synthetic API-key-like value was detected.
- Detection returned a non-zero exit code.
- Synthetic test file was removed.

**Status:** Locally validated.

### SEC-02 — Pre-commit Secret Protection

**Threat:** A developer accidentally commits sensitive information.

**Implementation:**
- pre-commit executes Gitleaks before a local commit.
- The hook uses the Project 03 Gitleaks configuration.
- The scan covers the Project 03 working directory.

**Enforcement:** A failed Gitleaks scan prevents the commit from proceeding through the hook.

**Validation evidence:**
- Pre-commit configuration validation passed.
- Clean pre-commit scan passed.
- Synthetic secret test was detected and blocked.

**Limitation:** The configured directory scan is broader than staged-file-only scanning. Untracked files containing secrets in the Project 03 directory can also block a commit.

**Status:** Locally validated.

### SEC-03 — Static Application Security Testing

**Threat:** Insecure application code introduces exploitable vulnerabilities.

**Implementation:**

Semgrep custom rules are maintained in:

`policies/semgrep-rules/python-security.yml`

The rules detect:

1. Flask debug mode enabled.
2. Subprocess execution with `shell=True`.
3. Unsafe pickle deserialization.

**Enforcement:** Semgrep runs in blocking mode using `--error`.

**Validation evidence:**
- Configuration validation passed.
- Three custom rules were detected in synthetic vulnerable code.
- Blocking-mode execution returned a non-zero exit code.
- Clean application scan reported zero findings.

**Status:** Locally validated.

### SEC-04 — Application Unit Testing

**Threat:** Application changes introduce functional regressions or remove expected security headers.

**Implementation:**
- pytest validates homepage behavior.
- pytest validates the health endpoint.
- pytest validates security response headers.

**Enforcement:** Failed tests cause the CI job to fail.

**Validation evidence:**
- Three unit tests passed locally.

**Status:** Locally validated.

### SEC-05 — Dependency Vulnerability Auditing

**Threat:** Vulnerable third-party libraries introduce known security weaknesses into the application or development environment.

**Implementation:**
- pip-audit checks `requirements-dev.txt`.
- The development requirements include production requirements.
- Dependency versions are pinned.

**Enforcement:** Audit findings or execution failures that produce a non-zero exit code fail the CI job.

**Validation evidence:**
- Production dependency audit: no known vulnerabilities found.
- Development dependency audit: no known vulnerabilities found.

**Status:** Locally validated.

### SEC-06 — Infrastructure-as-Code Security

**Threat:** Insecure infrastructure configuration creates risks such as public storage exposure, missing encryption, or unrestricted access.

**Implementation:**
- Terraform defines secure artifact-storage resources.
- Checkov scans the Terraform configuration.
- Custom configuration is maintained in `policies/checkov-config/checkov.yaml`.
- Exceptions are documented separately.

**Enforcement:** Failed Checkov checks fail the CI job.

**Validation evidence:**

| Metric | Result |
|---|---:|
| Passed | 63 |
| Failed | 0 |
| Skipped | 9 |
| Parsing errors | 0 |
| Resources evaluated | 15 |

**Status:** Locally validated.

### SEC-07 — Non-root Container Configuration

**Threat:** Running application processes as root increases the potential impact of container compromise.

**Implementation:**
- Dockerfile creates a dedicated `appuser`.
- The application runs using the Dockerfile `USER appuser` directive.
- CI checks for the expected non-root configuration.

**Enforcement:** A missing non-root configuration causes the container job to fail.

**Validation evidence:**
- Dockerfile configuration includes `USER appuser`.

**Status:** Configuration implemented; hosted CI execution pending.

### SEC-08 — Container Vulnerability Scanning

**Threat:** Vulnerable operating-system packages or application libraries are included in the container image.

**Implementation:**
- GitHub Actions builds the application image.
- Trivy scans the image.
- Both operating-system and application-library vulnerabilities are evaluated.
- Critical findings are configured to fail the scan.
- Unfixed vulnerabilities are excluded from the blocking scan.

**Enforcement:** Critical findings cause the Trivy action to return a non-zero exit code.

**Validation evidence:**
- Workflow configuration and static validation completed.
- Local Docker Engine unavailable.
- Hosted image build and Trivy execution not yet verified.

**Status:** Implemented; hosted CI validation pending.

### SEC-09 — Restricted GitHub Actions Permissions

**Threat:** Excessive workflow permissions increase the potential impact of a compromised workflow or third-party action.

**Implementation:**
- Workflow-level permissions are restricted to `contents: read`.
- No AWS deployment credentials or permissions are required.

**Enforcement:** Workflow permissions are explicitly declared.

**Validation evidence:**
- Static workflow validation confirmed the restricted permission configuration.

**Status:** Configuration validated; hosted execution pending.

### SEC-10 — Third-party Action Pinning

**Threat:** Mutable action references can introduce unexpected changes or supply-chain compromise.

**Implementation:**
- External GitHub Actions are pinned to full commit SHAs.
- Version comments identify the corresponding releases.

**Enforcement:** Workflow review verifies that action references use full commit SHAs.

**Validation evidence:**
- All 10 action references passed local SHA-format validation.

**Status:** Locally validated.

### SEC-11 — Security Exception Governance

**Threat:** Unexplained security exclusions can conceal real vulnerabilities or misconfigurations.

**Implementation:**
- Checkov exceptions are documented in `policies/exceptions/README.md`.
- Each exception includes rationale, risk, compensating controls, owner, and review information.

**Enforcement:** Exceptions are subject to documented review rather than silently ignored.

**Validation evidence:**
- Seven exception justifications documented.
- Self-review status explicitly identified as a portfolio demonstration decision.

**Status:** Documentation completed; periodic review remains necessary.

### SEC-12 — Pull Request and Merge Enforcement

**Threat:** Changes containing failed security checks are merged into the main branch.

**Implementation:**
- GitHub Actions runs on pull requests targeting `main`.
- The workflow provides five independent security job results.
- GitHub branch protection or rulesets must require these status checks.

**Enforcement:** Required status checks should prevent merging when a required job fails.

**Validation evidence:**
- Workflow triggers and job structure passed static validation.
- Branch ruleset configuration and negative pull-request testing remain outstanding.

**Status:** Workflow configured; merge enforcement pending verification.

## 4. Security Testing Summary

| Test Scenario | Expected Result | Recorded Result |
|---|---|---|
| Clean Gitleaks scan | Pass | Pass |
| Synthetic secret introduced | Fail | Detected and blocked |
| Clean Semgrep scan | Pass | Pass |
| Three synthetic insecure code patterns | Fail | All three detected |
| Application unit tests | Pass | 3 passed |
| Production dependency audit | Pass | No known vulnerabilities |
| Development dependency audit | Pass | No known vulnerabilities |
| Final Checkov scan | No failed checks | 63 passed, 0 failed |
| Docker non-root configuration | Pass | Configured |
| Trivy Critical vulnerability scan | Pass if no blocking findings | Hosted execution pending |
| Workflow SHA pinning | Pass | 10 references validated |
| Required branch protection | Enforced | Pending verification |

## 5. Exception Management

Security exceptions must not become permanent undocumented bypasses.

The current Checkov exceptions are maintained in:

`policies/exceptions/README.md`

Recommended review requirements:

- Technical justification.
- Business or operational rationale.
- Risk assessment.
- Compensating controls.
- Named owner.
- Review date.
- Expiration or remediation target where appropriate.

Exceptions should be removed once the underlying security requirement can be satisfied.

## 6. Recommended Future Controls

The following controls are outside the current implementation scope but would strengthen a production CI/CD platform:

| Enhancement | Security Benefit |
|---|---|
| Software Bill of Materials generation | Improves dependency transparency |
| Container image signing | Supports image authenticity verification |
| Build provenance and attestations | Improves supply-chain traceability |
| Dynamic Application Security Testing | Detects runtime application vulnerabilities |
| License compliance scanning | Identifies dependency licensing risks |
| Centralized security findings | Improves reporting and governance |
| Automated exception expiry | Reduces long-lived security bypasses |
| Deployment approval gates | Adds release governance |

## 7. Overall Control Status

The project has implemented and locally validated the primary application, secret, dependency, infrastructure, and SAST controls.

The remaining verification work is focused on hosted container scanning, actual GitHub Actions execution, branch protection, negative pull-request testing, and final evidence collection.

This matrix describes the demonstrated implementation and does not represent an independent security certification or production compliance assessment.