# CLI Security Validation Evidence

## Purpose

This directory contains command-line evidence collected for Project 03 — CI/CD Security Pipeline.

The evidence demonstrates local validation of application tests, secret detection, dependency security, Terraform configuration, Infrastructure as Code policies, and custom SAST rules.

## Evidence collection

Run the collector from the portfolio repository root using PowerShell:

```powershell
.\03-CICD-Security-Pipeline\scripts\collect-evidence.ps1
```

The script creates a timestamped evidence directory under:

```text
evidence/cli/
```

Each run includes a validation summary and individual command output logs.

## Latest validation run

**Run directory:** `run-20261204-141551`
**Date:** 4 December 2026
**Platform:** Windows 11 / Windows PowerShell 5.1
**Python:** 3.15.2
**Result:** 10 passed, 0 failed

| Validation | Result | Evidence |
|---|---|---|
| Pytest unit tests | PASS — 3 tests | `pytest-unit-tests` |
| Gitleaks directory scan | PASS — no leaks found | `gitleaks-clean-scan` |
| Pre-commit configuration | PASS | `pre-commit-config-validation` |
| Pre-commit Gitleaks hook | PASS | `pre-commit-gitleaks-scan` |
| Production dependency audit | PASS — no known vulnerabilities | `pip-audit-production` |
| Development dependency audit | PASS — no known vulnerabilities | `pip-audit-development` |
| Terraform formatting | PASS | `terraform-format-validation` |
| Terraform configuration validation | PASS | `terraform-configuration-validation` |
| Checkov IaC scan | PASS — zero failed checks | `checkov-infrastructure-scan` |
| Semgrep SAST | PASS — zero findings | `semgrep-sast-scan` |

All ten checks returned exit code `0`.

## Detailed security scan results

### 1. Secret detection — Gitleaks

- Gitleaks version: 8.30.1
- Project directory scan completed successfully.
- No secrets detected in the clean project scan.
- A separate synthetic test confirmed that Gitleaks detects a deliberately introduced test secret.
- The pre-commit hook was also tested and successfully blocked the synthetic secret.

The local Gitleaks directory scan covers the Project 03 working directory, not only staged Git changes.

### 2. Static Application Security Testing — Semgrep

- Semgrep version: 1.188.0
- Executed through WSL2 Ubuntu.
- Custom rules validated:
  - Flask debug mode.
  - Python subprocess calls using `shell=True`.
  - Unsafe Python pickle deserialization.
- Two tracked Python files scanned.
- Three custom rules executed.
- Zero findings.

Synthetic vulnerable code was separately tested to verify that all three custom rules detect their intended patterns and that blocking mode returns a non-zero exit code.

### 3. Dependency security — pip-audit

Both dependency sets were audited:

- `requirements.txt`
- `requirements-dev.txt`

Result: No known vulnerabilities found in either dependency set at the time of the scan.

### 4. Infrastructure as Code — Terraform and Checkov

Terraform formatting and configuration validation both succeeded.

Checkov final report:

| Metric | Result |
|---|---:|
| Terraform resources | 15 |
| Passed checks | 63 |
| Failed checks | 0 |
| Skipped checks | 9 |
| Parsing errors | 0 |
| Checkov version | 3.1.47 |

The nine skipped checks are associated with documented exceptions in:

```text
policies/exceptions/README.md
```

The exceptions include justified KMS key administration, S3 access-log configuration, event notification, and cross-region replication decisions.

The Checkov JSON report is maintained at:

```text
reports/checkov-final.json
```

### 5. Application tests

Pytest completed successfully:

```text
3 passed
```

Tests cover:

- Homepage response.
- Health endpoint.
- HTTP security response headers.

## Scope and limitations

### Container build and image scanning

Docker Engine was unavailable in the local Windows environment. Therefore:

- A local Docker image build was not completed.
- A local Trivy image vulnerability scan was not completed.
- The Dockerfile non-root configuration is included in the project.
- Docker build and Trivy scanning are configured as a separate GitHub Actions job.

These checks must be validated using the hosted GitHub Actions runner before they are reported as passed.

### Terraform deployment

Terraform was initialized, formatted, and validated. Checkov performed static configuration analysis.

**No `terraform apply` was executed.** No AWS infrastructure deployment is claimed by this evidence.

### GitHub Actions and branch protection

The workflow has been prepared, but its hosted execution, required status checks, branch protection, and negative pull-request merge-blocking test must still be verified.

## Reproducibility

To generate another evidence run:

```powershell
.\03-CICD-Security-Pipeline\scripts\collect-evidence.ps1
```

Review the resulting timestamped directory and its `validation-summary.json`.

To inspect the final Checkov report:

```powershell
Get-Content .\03-CICD-Security-Pipeline\reports\checkov-final.json -Raw
```

## Security evidence handling

- Do not commit AWS credentials, access keys, tokens, private keys, or secrets.
- Review generated logs before publishing them.
- Keep synthetic detection-test secrets out of committed files.
- Preserve the Checkov exception documentation alongside scan evidence.
- Treat local validation and hosted CI validation as separate evidence sources.

## Conclusion

The local validation stage for Project 03 completed successfully with **10 of 10 checks passing**.

Hosted Docker/Trivy execution, GitHub Actions verification, and branch-protection enforcement remain outstanding and must be completed before the CI/CD security pipeline can be considered fully validated end to end.
