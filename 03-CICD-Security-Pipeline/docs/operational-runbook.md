# Operational Runbook — CI/CD Security Pipeline

## 1. Purpose

This runbook describes how to operate and maintain the CI/CD Security Pipeline.

It covers:

- Local development environment setup.
- Application testing.
- Secret scanning.
- Pre-commit enforcement.
- Static application security testing.
- Dependency vulnerability auditing.
- Terraform validation.
- Infrastructure security scanning.
- Container security checks.
- GitHub Actions execution.
- Troubleshooting and maintenance.

## 2. Project Environment

### Project location

```text
AWS-Cloud-Security-Engineering-Portfolio/
└── 03-CICD-Security-Pipeline/
```

### Required tools

| Tool | Purpose |
|---|---|
| Python 3.12 | Application and CI runtime |
| Python virtual environment | Dependency isolation |
| Git | Source control |
| Gitleaks | Secret detection |
| pre-commit | Local commit enforcement |
| Semgrep | Static application security testing |
| pip-audit | Dependency vulnerability auditing |
| Terraform | Infrastructure as Code |
| Checkov | Infrastructure security scanning |
| Docker | Container image build |
| Trivy | Container vulnerability scanning |
| GitHub Actions | Hosted CI/CD automation |

### Local environment notes

The project was developed on Windows 11 using PowerShell and Ubuntu WSL2.

Semgrep was installed in WSL2 using pipx. Its executable was available at:

```text
/home/innovatus-bryan/.local/bin/semgrep
```

Docker Engine was unavailable during local validation. Container build and Trivy image scanning must therefore be verified on a hosted runner or another environment with Docker Engine available.

## 3. Initial Setup

Open PowerShell at the portfolio repository root.

```powershell
Set-Location "C:\Users\INNOVATUS-BRYAN\Documents\Side Project\AWS-Cloud-Security-Engineering-Portfolio"

Set-Location ".\03-CICD-Security-Pipeline"
```

### Activate Python environment

```powershell
.\.venv\Scripts\Activate.ps1
```

If the virtual environment does not exist:

```powershell
py -3.15 -m venv .venv

.\.venv\Scripts\Activate.ps1
```

### Install dependencies

```powershell
python -m pip install --upgrade pip

python -m pip install -r requirements-dev.txt
```

### Verify installed tools

```powershell
python --version

git --version

gitleaks version

pre-commit --version

pip-audit --version

checkov --version

terraform version

docker --version

trivy --version
```

Verify Semgrep from WSL:

```powershell
wsl -e /home/innovatus-bryan/.local/bin/semgrep --version
```

## 4. Application Operations

### Run application tests

```powershell
python -m pytest .\tests -v
```

Expected result:

- Three tests pass.
- Zero test failures.

### Run the application locally

```powershell
python .\app\app.py
```

The application listens on port 5000.

Test the homepage:

```powershell
Invoke-RestMethod http://127.0.0.1:5000/
```

Test the health endpoint:

```powershell
Invoke-RestMethod http://127.0.0.1:5000/health
```

Stop the application with `Ctrl+C`.

## 5. Secret Scanning Operations

### Scan the project directory

```powershell
gitleaks dir . `
  --config .gitleaks.toml `
  --redact `
  --no-banner
```

Expected result: No leaks found.

### Run the pre-commit hook

From the portfolio repository root:

```powershell
pre-commit run `
  --config "03-CICD-Security-Pipeline/.pre-commit-config.yaml" `
  gitleaks
```

Expected result: Gitleaks hook passes.

### Troubleshooting

If the scan detects a credential:

1. Do not commit or publish the affected file.
2. Identify the source of the exposed value.
3. Revoke or rotate the affected credential if it is genuine.
4. Remove the secret from the working files.
5. Review Git history if the secret was previously committed.
6. Re-run Gitleaks.
7. Confirm the clean scan before committing.

Removing a secret from the latest file does not invalidate a credential that has already been exposed.

The current pre-commit hook scans the entire Project 03 directory, not only staged files.

## 6. Semgrep SAST Operations

### Run custom security rules

From the Project 03 directory, convert the Windows path to a WSL path:

```powershell
$projectWindows = (Get-Location).Path

$drive = $projectWindows.Substring(0, 1).ToLower()

$remainingPath = $projectWindows.Substring(3).Replace("\", "/")

$projectWsl = "/mnt/$drive/$remainingPath"
```

Run Semgrep:

```powershell
wsl -e bash -lc "cd '$projectWsl' && /home/innovatus-bryan/.local/bin/semgrep scan --config policies/semgrep-rules/python-security.yml --project-root `"`$PWD`" --error app tests"
```

Expected result: Zero findings in the current application and tests.

### Update security rules

Custom rules are maintained in:

```text
policies/semgrep-rules/python-security.yml
```

When adding a rule:

1. Assign a unique rule ID.
2. Define the vulnerability pattern.
3. Select an appropriate severity.
4. Include a clear remediation message.
5. Test against synthetic vulnerable code.
6. Confirm the clean application scan still passes.

## 7. Dependency Audit Operations

### Audit application dependencies

```powershell
pip-audit -r requirements.txt
```

### Audit development dependencies

```powershell
pip-audit -r requirements-dev.txt
```

### Dependency remediation

If a vulnerable dependency is detected:

1. Identify the affected package and vulnerability.
2. Review the available fixed package versions.
3. Update the pinned dependency version.
4. Reinstall the dependencies.
5. Run the application tests.
6. Re-run pip-audit.
7. Commit the updated requirements and validation evidence.

Do not suppress a vulnerability merely to obtain a passing pipeline result without documenting the risk and justification.

## 8. Terraform and Checkov Operations

### Format Terraform files

```powershell
terraform -chdir=terraform fmt -recursive
```

### Validate Terraform configuration

```powershell
terraform -chdir=terraform validate
```

### Scan Terraform with Checkov

```powershell
checkov `
  --directory terraform `
  --config-file policies/checkov-config/checkov.yaml `
  --quiet `
  --compact
```

### Review scan results

The final locally validated baseline was:

- 63 passed.
- 0 failed.
- 9 skipped.
- 0 parsing errors.
- 15 resources evaluated.

Review documented exceptions in:

```text
policies/exceptions/README.md
```

### Important deployment restriction

This project does not require deployment of the Terraform infrastructure.

Do not run:

```powershell
terraform apply
```

The objective is to demonstrate Infrastructure as Code security validation without creating unnecessary AWS resources.

## 9. Container Security Operations

### Review the Dockerfile

Confirm that the application runs as a non-root user:

```dockerfile
USER appuser
```

### Build the container image

Run only in an environment where Docker Engine is available:

```powershell
docker build --pull -t cicd-security-demo:local .
```

### Run the container

```powershell
docker run --rm -p 5000:5000 cicd-security-demo:local
```

Test the health endpoint from another terminal:

```powershell
Invoke-RestMethod http://127.0.0.1:5000/health
```

### Scan the image with Trivy

```powershell
trivy image `
  --severity CRITICAL `
  --ignore-unfixed `
  --exit-code 1 `
  cicd-security-demo:local
```

A non-zero exit code indicates a blocking finding or scan execution failure. Review the Trivy output to determine the cause.

Do not interpret a failed scan as proof that a specific vulnerability exists without reviewing its findings.

## 10. GitHub Actions Operations

Workflow location:

```text
.github/workflows/cicd-security-pipeline.yml
```

The workflow runs on:

- Pushes to `main` when relevant project files change.
- Pull requests targeting `main` when relevant project files change.
- Manual execution using `workflow_dispatch`.

### Expected security jobs

1. Unit Tests and Semgrep SAST.
2. Gitleaks Secret Detection.
3. Python Dependency Vulnerability Audit.
4. Checkov Infrastructure as Code Scan.
5. Docker Build and Trivy Image Scan.

### Review a workflow execution

After publishing the project:

1. Open the central GitHub repository.
2. Select the Actions tab.
3. Open the CI-CD Security Pipeline workflow.
4. Select the latest execution.
5. Review all five jobs.
6. Investigate any failed job.
7. Confirm that all required jobs pass before treating the change as validated.

### Branch protection

Configure a GitHub branch ruleset for `main`.

Recommended settings:

- Require a pull request before merging.
- Require the five security job checks to pass.
- Require branches to be up to date where appropriate.
- Prevent direct pushes where practical.
- Restrict bypass permissions.
- Require conversation resolution where appropriate.

The exact required status-check names should be selected from the checks reported by an actual successful workflow execution.

## 11. Troubleshooting Guide

| Problem | Possible Cause | Recommended Action |
|---|---|---|
| Python import failure | Virtual environment not activated | Activate `.venv` and reinstall dependencies |
| pytest failure | Application or test regression | Review traceback and correct the issue |
| Gitleaks finding | Exposed credential or false positive | Investigate and rotate genuine credentials |
| Pre-commit failure | Secret found in project directory | Remove or rotate the credential and rescan |
| Semgrep command not found in WSL | WSL PATH does not include pipx binaries | Use the absolute Semgrep executable path |
| Semgrep scans unexpected files | Ignore configuration or project root mismatch | Review `.semgrepignore` and `--project-root` |
| pip-audit failure | Vulnerable or unavailable package | Review package findings and dependency resolution |
| Checkov failure | Infrastructure policy violation | Review failed check IDs and remediate |
| Terraform validation failure | Invalid configuration or provider issue | Review Terraform diagnostic output |
| Docker daemon unavailable | Docker Engine is not running | Start Docker Engine or use a hosted runner |
| Trivy scan failure | Image unavailable or blocking findings | Verify image build and inspect scan output |
| GitHub Actions failure | Runner, dependency, or policy issue | Inspect the failed job logs |

## 12. Maintenance Requirements

Recommended maintenance activities:

| Frequency | Activity |
|---|---|
| Every pull request | Review all required security checks |
| Every dependency change | Run pytest and pip-audit |
| Every Terraform change | Run fmt, validate, and Checkov |
| Every Dockerfile change | Review non-root configuration and rebuild image |
| Monthly | Review tool versions and workflow dependencies |
| Quarterly | Review security exceptions and compensating controls |
| After a security incident | Review credentials, workflow permissions, and pipeline integrity |

Tool and dependency upgrades should be tested before being merged into the main branch.

## 13. Operational Security Principles

- Never commit AWS credentials or application secrets.
- Use least-privilege permissions for automation.
- Pin external GitHub Actions to full commit SHAs.
- Keep dependencies updated.
- Treat Critical vulnerability findings as blocking.
- Review security exceptions periodically.
- Keep security evidence free of credentials and sensitive values.
- Do not deploy infrastructure without an explicit cost and security review.
- Preserve scan reports and relevant CI execution evidence.

## 14. Current Operational Status

| Component | Status |
|---|---|
| Flask application | Validated |
| pytest | Validated |
| Gitleaks | Validated |
| pre-commit | Validated |
| Semgrep | Validated |
| pip-audit | Validated |
| Terraform fmt and validate | Validated |
| Checkov | Validated |
| Docker non-root configuration | Verified |
| Local Docker image build | Pending |
| Local Trivy image scan | Pending |
| GitHub Actions hosted execution | Pending |
| Branch protection | Pending |
| Negative pull-request testing | Pending |

The runbook should be updated whenever the pipeline architecture, tools, security policies, or operational procedures change.