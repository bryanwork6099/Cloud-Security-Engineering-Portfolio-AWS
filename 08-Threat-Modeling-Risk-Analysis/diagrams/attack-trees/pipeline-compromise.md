# Attack Tree - CI/CD Pipeline Compromise

## 1. Purpose

This attack tree examines potential paths an attacker could use to compromise Project 03 - CI/CD Security Pipeline.

It focuses on source-code integrity, GitHub Actions workflows, third-party actions, dependency security, secrets, and pipeline execution.

These scenarios represent potential threats. They do not imply that the pipeline has been compromised or that the documented attacks have been performed.

## 2. Attack Objective

**Root Goal:** Compromise the CI/CD pipeline to introduce malicious code, bypass security checks, expose sensitive information, or influence build outputs.

## 3. Attack Tree Diagram

```mermaid id="cicdcomp"
flowchart TD
    ROOT{"Compromise CI/CD pipeline"}

    ROOT --> A["Compromise source repository"]
    ROOT --> B["Abuse workflow execution"]
    ROOT --> C["Compromise dependencies or actions"]
    ROOT --> D["Expose or misuse credentials"]
    ROOT --> E["Bypass security validation"]

    A --> A1["Compromise contributor account"]
    A --> A2["Introduce unauthorized code changes"]
    A --> A3["Modify workflow configuration"]
    A1 --> A4["Submit malicious repository changes"]
    A2 --> A4
    A3 --> A4

    B --> B1["Abuse workflow triggers"]
    B --> B2["Exploit excessive workflow permissions"]
    B --> B3["Influence untrusted workflow input"]
    B1 --> B4["Execute unintended pipeline activity"]
    B2 --> B4
    B3 --> B4

    C --> C1["Use compromised third-party action"]
    C --> C2["Introduce vulnerable dependency"]
    C --> C3["Use untrusted container image"]
    C1 --> C4["Execute malicious build behavior"]
    C2 --> C4
    C3 --> C4

    D --> D1["Expose repository secret"]
    D --> D2["Leak credential through logs"]
    D --> D3["Abuse an overprivileged token"]
    D1 --> D4["Gain unauthorized access"]
    D2 --> D4
    D3 --> D4

    E --> E1["Disable or weaken security job"]
    E --> E2["Alter scan configuration"]
    E --> E3["Bypass required review"]
    E1 --> E4["Allow unsafe changes to proceed"]
    E2 --> E4
    E3 --> E4

    A4 --> IMPACT["Pipeline integrity compromised"]
    B4 --> IMPACT
    C4 --> IMPACT
    D4 --> IMPACT
    E4 --> IMPACT

    IMPACT --> RESULT["Malicious build output, secret exposure,<br/>or unauthorized code changes"]
```

## 4. Attack Path Analysis

### Path A - Source Repository Compromise

**Entry condition:** An attacker gains unauthorized access to a contributor account or repository write permissions.

**Potential progression:**

1. Obtain access to a repository account.
2. Introduce unauthorized source-code or workflow changes.
3. Submit changes through a repository event that triggers CI.
4. Attempt to weaken validation or introduce malicious behavior.
5. Influence pipeline execution or resulting artifacts.

**Existing controls:**

- GitHub Actions workflow permissions are globally restricted to `contents: read`.
- Workflow concurrency cancellation is configured.
- Workflow actions are pinned to full commit SHAs.
- Automated tests and security scanning jobs are defined.

**Residual concern:** Repository access control, branch protection, and required status checks are not established by the available evidence.

### Path B - Workflow Execution Abuse

**Entry condition:** An attacker influences a workflow trigger, input, or execution context.

**Potential progression:**

1. Submit changes or inputs that cause a workflow to run.
2. Attempt to influence workflow behavior through untrusted input.
3. Exploit unsafe workflow scripting or excessive permissions.
4. Attempt to access runner resources or modify build outputs.

**Existing controls:**

- Workflow triggers are defined for pushes to `main`, pull requests to `main`, and manual dispatch.
- Global workflow permissions are restricted to `contents: read`.
- Workflow concurrency is configured to cancel superseded runs.

**Residual concern:** Workflow-level security still depends on safe handling of untrusted input, job permissions, and repository governance.

### Path C - Dependency or Third-Party Action Compromise

**Entry condition:** A dependency, container image, or third-party action contains malicious or vulnerable code.

**Potential progression:**

1. Introduce or exploit a compromised dependency or action.
2. Cause the pipeline to retrieve and execute the affected component.
3. Attempt to influence tests, scans, or build outputs.
4. Attempt to expose runner data or alter generated artifacts.

**Existing controls:**

- Third-party GitHub Actions are pinned to full commit SHAs.
- `pip-audit` checks Python dependencies.
- Semgrep performs static analysis.
- Trivy is configured to scan container images for CRITICAL vulnerabilities.

**Residual concern:** SHA pinning provides version immutability but does not independently establish that a pinned action is safe. Hosted Trivy execution has not been established by the available evidence.

### Path D - Credential Exposure or Misuse

**Entry condition:** A credential is exposed through repository content, logs, workflow configuration, or an overprivileged token.

**Potential progression:**

1. Introduce or expose a credential.
2. Cause the pipeline to process or log sensitive material.
3. Obtain access to the exposed credential.
4. Attempt unauthorized access to connected services.

**Existing controls:**

- Gitleaks is included in the workflow.
- A synthetic secret was successfully detected during local validation.
- The workflow has no configured AWS deployment or AWS credential flow in the documented scope.

**Residual concern:** Gitleaks does not guarantee detection of every secret exposure. Repository secrets and workflow logs still require appropriate protection and review.

### Path E - Security Validation Bypass

**Entry condition:** An attacker can modify workflow definitions, scan configuration, or repository governance settings.

**Potential progression:**

1. Weaken or disable a security check.
2. Modify scan configuration to reduce coverage.
3. Attempt to merge or retain changes without required validation.
4. Allow unsafe code or infrastructure changes to proceed.

**Existing controls:**

- Automated tests and security scanning jobs are defined.
- Local validation was performed for pytest, Semgrep, Gitleaks, pip-audit, and Checkov.
- Workflow actions are pinned to full commit SHAs.

**Residual concern:** GitHub branch protection and required status checks have not been verified. Hosted workflow execution and merge-blocking behavior are also unverified.

## 5. Security Control Mapping

| Attack path | Existing control | Additional recommended protection |
|---|---|---|
| Repository compromise | Read-only workflow permissions, automated checks | MFA, least-privilege repository access, branch protection |
| Workflow abuse | Restricted permissions, controlled triggers | Review untrusted inputs, minimize job-level permissions |
| Dependency compromise | SHA-pinned actions, pip-audit, Semgrep, Trivy configuration | Dependency update review, trusted registries, artifact provenance |
| Credential exposure | Gitleaks, no AWS deployment credentials in scope | Secret scanning enforcement, credential rotation, log review |
| Validation bypass | Multiple security jobs defined | Required status checks, protected workflow files, independent review |

## 6. Risk Assessment Considerations

The following scenarios should be prioritized in the consolidated risk register:

- Unauthorized repository or workflow modification.
- Compromised third-party actions or dependencies.
- Secret exposure through repository content or workflow logs.
- Weak workflow permissions or unsafe input handling.
- Security checks bypassed because repository governance is insufficient.

Numerical risk scores are maintained in the consolidated risk register using Likelihood × Impact.

## 7. Detection and Investigation Considerations

Relevant evidence may include:

- GitHub repository audit events.
- Pull request and commit history.
- GitHub Actions workflow run logs.
- Gitleaks and Semgrep findings.
- Dependency audit reports.
- Checkov and Trivy scan results.
- Changes to workflow permissions and repository settings.

The presence of a workflow job does not establish that it has executed successfully. Local validation results must remain distinct from hosted workflow execution results.

## 8. Assumptions and Limitations

- The pipeline does not contain an AWS deployment stage.
- No AWS OIDC federation or AWS credential usage is established in the documented workflow.
- Local validation results are documented separately from hosted GitHub Actions execution.
- Docker Engine was unavailable during local validation.
- Hosted Docker build and Trivy execution are not established.
- Branch protection and required status checks are unverified.
- The model does not claim a successful malicious pipeline execution or penetration test.

## 9. Conclusion

Project 03 reduces CI/CD risk through restricted workflow permissions, SHA-pinned actions, automated testing, secret scanning, static analysis, dependency auditing, infrastructure scanning, and configured container scanning.

The most important remaining concerns are repository governance, workflow integrity, third-party dependency trust, and verification that security checks are enforced in the hosted repository environment.

Branch protection, required status checks, hosted workflow execution, and successful Trivy scanning must not be treated as verified until supported by evidence.