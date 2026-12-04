# Screenshot Evidence

## Purpose

This directory contains visual evidence of the local security validation performed for Project 03 — CI/CD Security Pipeline.

## Local validation screenshots

| File | Evidence | Result |
|---|---|---|
| `01-pytest-unit-tests.png` | Flask application unit tests | 3 tests passed |
| `02-gitleaks-precommit.png` | Gitleaks directory scan and pre-commit hook | No leaks found; hook passed |
| `03-pip-audit.png` | Python dependency vulnerability audit | No known vulnerabilities found |
| `04-terraform-checkov.png` | Terraform validation and Checkov IaC scan | 63 passed, 0 failed, 9 skipped |
| `05-semgrep-sast.png` | Custom Semgrep security rules | 3 rules, 2 files, 0 findings |

## Evidence interpretation

These screenshots demonstrate successful local validation. They do not establish that the hosted GitHub Actions workflow or branch-protection controls have passed.

The following screenshots are pending:

- GitHub Actions workflow with all five jobs successful, including Docker build and Trivy image scanning.
- GitHub branch protection or ruleset requiring the five security checks.
- Negative pull-request test demonstrating that a failing required check prevents merging.

## Security considerations

- Screenshots should not expose credentials, access keys, tokens, private keys, or other secrets.
- Synthetic secret-detection test values must not be committed.
- Local and hosted CI results must be reported separately.