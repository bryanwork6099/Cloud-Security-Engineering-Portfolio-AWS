# Validation Report — CI/CD Security Pipeline

## 1. Report Information

| Field | Value |
|---|---|
| Project | 03 — CI/CD Security Pipeline |
| Validation date | 2026-12-04 |
| Environment | Windows 11, PowerShell, Ubuntu WSL2 |
| AWS Region | ap-southeast-1 |
| Application | Flask CI/CD Security Demo |
| Infrastructure deployment | Not performed |
| Validation approach | Local testing and static CI workflow validation |

## 2. Validation Objectives

The validation process confirms that:

- Application functionality and security headers work as expected.
- Secret detection identifies synthetic credentials.
- Pre-commit prevents commits when secrets are detected.
- Semgrep identifies configured insecure Python patterns.
- Python dependencies are checked for known vulnerabilities.
- Terraform configuration passes formatting and validation.
- Checkov identifies infrastructure security issues and validates documented exceptions.
- Container configuration specifies a non-root user.
- GitHub Actions workflow configuration contains the intended security jobs and restrictions.

## 3. Application Testing

### Test command

```powershell
python -m pytest .\tests -v
```

### Results

| Test | Expected Result | Actual Result |
|---|---|---|
| Homepage endpoint | HTTP 200 | Passed |
| Health endpoint | HTTP 200 | Passed |
| Security response headers | All expected headers present | Passed |

**Summary:**

- Tests passed: 3
- Tests failed: 0

**Status:** PASS

## 4. Secret Detection Validation

### Clean directory scan

```powershell
gitleaks dir . `
  --config .gitleaks.toml `
  --redact `
  --no-banner
```

Expected result:

- No secrets detected.
- Exit code 0.

Actual result:

- No leaks found.
- Exit code 0.

### Synthetic secret detection

A temporary synthetic API-key-like value was introduced into a test file.

Expected result:

- Gitleaks identifies the value.
- Scan returns a non-zero exit code.

Actual result:

- Generic API key rule detected the test value.
- Exit code 1.
- Temporary test file removed.

**Status:** PASS

## 5. Pre-commit Validation

### Configuration validation

```powershell
pre-commit validate-config --config .pre-commit-config.yaml
```

Expected result: Valid configuration.

Actual result: Passed.

### Clean scan

```powershell
pre-commit run --config .pre-commit-config.yaml gitleaks
```

Expected result: Gitleaks hook passes.

Actual result: Passed.

### Synthetic secret blocking test

A temporary synthetic secret was introduced inside the Project 03 directory.

Expected result:

- Gitleaks detects the secret.
- Pre-commit returns a failure.
- The commit is blocked by the hook.

Actual result:

- Secret detected.
- Pre-commit failed as expected.
- Exit code 1.
- Temporary test file removed.

**Status:** PASS

## 6. Semgrep SAST Validation

### Configuration validation

Semgrep version:

```text
1.188.0
```

Custom rule configuration:

```text
policies/semgrep-rules/python-security.yml
```

### Security rules tested

| Rule | Vulnerability Pattern |
|---|---|
| cicd.flask.debug-mode | Flask debug mode enabled |
| cicd.python.subprocess-shell-true | Subprocess execution with shell=True |
| cicd.python.unsafe-pickle | Unsafe pickle deserialization |

### Synthetic vulnerable-code test

Expected result:

- All three patterns are detected.
- Blocking-mode execution returns a non-zero exit code.

Actual result:

- Three findings detected.
- All three custom rules triggered.
- Blocking-mode exit code: 1.

### Clean application scan

Expected result: Zero findings.

Actual result:

```text
Findings: 0 (0 blocking)
Rules run: 3
Targets scanned: 2
Ran 3 rules on 2 files: 0 findings.
Semgrep exit code: 0
```

**Status:** PASS

## 7. Dependency Audit Validation

### Application dependency audit

```powershell
pip-audit -r requirements.txt
```

Expected result: No known vulnerabilities.

Actual result: No known vulnerabilities reported.

### Development dependency audit

```powershell
pip-audit -r requirements-dev.txt
```

Expected result: No known vulnerabilities.

Actual result: No known vulnerabilities reported.

**Status:** PASS

## 8. Terraform Validation

### Formatting

```powershell
terraform -chdir=terraform fmt -check -recursive
```

Expected result: No formatting changes required.

Actual result: Passed.

### Configuration validation

```powershell
terraform -chdir=terraform validate
```

Expected result: Configuration is valid.

Actual result: Passed.

### Infrastructure security scan

```powershell
checkov `
  --directory terraform `
  --config-file policies/checkov-config/checkov.yaml `
  --quiet `
  --compact
```

Final scan results:

| Metric | Result |
|---|---:|
| Passed checks | 63 |
| Failed checks | 0 |
| Skipped checks | 9 |
| Parsing errors | 0 |
| Resources evaluated | 15 |
| Checkov version | 3.1.47 |

**Status:** PASS

### Exception review

Seven Checkov exceptions are documented in:

`policies/exceptions/README.md`

These exceptions include technical rationale and compensating controls.

The exceptions are documented portfolio decisions, not independent production security approvals.

## 9. Container Security Validation

### Non-root user configuration

The Dockerfile contains:

```dockerfile
USER appuser
```

The GitHub Actions workflow checks this configuration before building the image.

Expected result: The image runs as a non-root user.

Actual result: Dockerfile configuration verified.

### Container image build and Trivy scan

The intended CI process is:

1. Build the application image.
2. Scan the image using Trivy.
3. Evaluate operating-system and application-library vulnerabilities.
4. Fail the job for detected Critical vulnerabilities.

Local validation limitation:

- Docker CLI is installed.
- Docker Engine was not running during local validation.
- Local image build was not performed.
- Local Trivy image scan was not performed.

**Status:** Configuration implemented; hosted execution pending.

## 10. GitHub Actions Workflow Validation

Workflow location:

`.github/workflows/cicd-security-pipeline.yml`

### Static validation

The workflow was checked for:

- YAML parsing.
- Push, pull-request, and manual triggers.
- Restricted `contents: read` permissions.
- Five expected jobs.
- SHA-pinned external actions.
- Dependency audit configuration.
- Semgrep project-root configuration.

Actual result:

| Validation | Result |
|---|---|
| YAML parsing | PASS |
| Workflow triggers | PASS |
| Restricted permissions | PASS |
| Five expected jobs | PASS |
| Ten SHA-pinned action references | PASS |
| Development dependency audit configured | PASS |
| Semgrep project-root configured | PASS |

### Hosted execution

The workflow has not yet been executed on GitHub-hosted runners.

The following remain pending:

- Actual GitHub Actions execution.
- Successful hosted Docker build.
- Successful hosted Trivy scan.
- Successful hosted dependency and infrastructure scan jobs.
- Required status-check configuration.
- Deliberately failing pull-request test.

**Status:** Static validation passed; hosted verification pending.

## 11. Infrastructure Deployment and Cost Validation

No Terraform apply or AWS infrastructure deployment was performed.

The project focuses on security automation and CI/CD validation rather than deploying persistent AWS resources.

| Activity | Status |
|---|---|
| Terraform initialization | Completed |
| Terraform formatting | Passed |
| Terraform validation | Passed |
| Checkov scan | Passed |
| Terraform apply | Not performed |
| AWS resources created by this project | None |

This avoids unnecessary AWS infrastructure charges during the local development and validation phase.

## 12. Consolidated Validation Results

| Security Area | Result |
|---|---|
| Flask application tests | PASS |
| Gitleaks clean scan | PASS |
| Gitleaks synthetic detection | PASS |
| Pre-commit secret blocking | PASS |
| Semgrep configuration | PASS |
| Semgrep synthetic detection | PASS |
| Semgrep clean application scan | PASS |
| Production dependency audit | PASS |
| Development dependency audit | PASS |
| Terraform formatting | PASS |
| Terraform validation | PASS |
| Checkov infrastructure scan | PASS |
| Docker non-root configuration | PASS |
| GitHub Actions static validation | PASS |
| Hosted Docker build and Trivy scan | PENDING |
| GitHub Actions hosted execution | PENDING |
| Branch protection | PENDING |
| Negative pull-request validation | PENDING |

## 13. Final Assessment

The local implementation and security validation activities have passed for the application, secret scanning, pre-commit enforcement, SAST, dependency auditing, Terraform validation, and infrastructure security scanning.

The container security workflow and GitHub Actions workflow are configured but require hosted execution before they can be reported as fully validated.

The project must not be marked fully complete until the hosted workflow, required status checks, and pull-request blocking behavior have been verified.

**Overall validation status:** Local validation completed; GitHub-hosted validation pending.