# Project 03 - CI/CD Security Pipeline Threat Model

## 1. Assessment Overview

**System:** Project 03 - CI/CD Security Pipeline
**Assessment Type:** Architecture-specific STRIDE threat model
**Primary Security Objectives:** Source code integrity, pipeline identity protection, dependency security, build integrity, vulnerability detection, and controlled release processes.

This assessment evaluates the documented GitHub Actions security pipeline. The pipeline performs application testing, static analysis, secret scanning, dependency auditing, infrastructure scanning, and container security checks.

The documented pipeline does not include AWS deployment credentials, OIDC-based AWS authentication, or an AWS production deployment stage. This assessment therefore focuses on the GitHub repository, workflow configuration, runner execution, software dependencies, and container build process.

## 2. Architecture and Components

The documented CI/CD architecture contains:

- A GitHub repository hosting the application source code and workflow configuration.
- A GitHub Actions workflow triggered by pushes to `main`, pull requests targeting `main`, and manual workflow dispatch.
- A global GitHub Actions permission setting of `contents: read`.
- Concurrency controls that cancel superseded workflow runs.
- A test and static analysis job using pytest and Semgrep.
- A secret-scanning job using Gitleaks.
- A dependency-audit job using pip-audit.
- An infrastructure-scanning job using Checkov.
- A container-security job that builds a Docker image, checks for non-root execution, and runs Trivy vulnerability scanning.
- GitHub-hosted workflow execution, with action dependencies pinned to full commit SHAs.

The workflow is designed to perform security checks before changes are accepted. However, hosted workflow execution, branch protection enforcement, and merge-blocking behavior are not established by the supplied evidence.

## 3. Pipeline Components and Security Checks

| Component | Security function | Validation status |
|---|---|---|
| pytest | Application test execution | Three local tests passed |
| Semgrep | Static application security analysis | Synthetic vulnerability rules detected locally |
| Gitleaks | Secret detection | Synthetic secret detected locally |
| pip-audit | Python dependency vulnerability audit | Local audit reported no known vulnerabilities |
| Checkov | Infrastructure configuration scanning | 63 passed, 0 failed, 9 skipped, 0 parse errors across 15 resources |
| Docker build | Container image creation | Hosted workflow step documented; local Docker engine unavailable |
| Non-root verification | Container runtime user check | Hosted workflow step documented; execution not established |
| Trivy | Container vulnerability scanning | Hosted workflow step documented; execution not established |

## 4. Trust Boundaries and Sensitive Assets

| Boundary | Description | Security significance |
|---|---|---|
| TB-CICD-01 | Developer-to-repository boundary | Protects source code and repository changes |
| TB-CICD-02 | Repository-to-workflow boundary | Controls which workflow definitions execute |
| TB-CICD-03 | GitHub Actions runner boundary | Protects execution environment and workflow credentials |
| TB-CICD-04 | Third-party action boundary | Controls trust in external workflow dependencies |
| TB-CICD-05 | Dependency and package boundary | Controls the integrity of application dependencies |
| TB-CICD-06 | Build artifact boundary | Protects container image integrity and provenance |
| TB-CICD-07 | Merge and release boundary | Controls whether validated changes can be accepted |

Sensitive assets include:

- Repository write permissions and administrator access.
- GitHub account credentials and authentication sessions.
- Workflow configuration files.
- GitHub Actions tokens and any future workflow secrets.
- Application source code and dependency manifests.
- Build artifacts and container images.
- Security scan results and workflow logs.
- Third-party action references and downloaded dependencies.

## 5. Pipeline Data Flow

1. A developer pushes a change to the repository, opens a pull request, or manually starts a workflow.
2. GitHub Actions evaluates the workflow trigger and starts the configured jobs.
3. The test and static analysis job installs project dependencies, runs pytest, and executes Semgrep.
4. The secret-scanning job runs Gitleaks against the repository content.
5. The dependency-audit job uses pip-audit to inspect Python dependencies.
6. The infrastructure-scanning job runs Checkov against infrastructure configuration.
7. The container-security job builds the Docker image, checks the configured runtime user, and invokes Trivy.
8. GitHub Actions records job outcomes and workflow logs.
9. Repository merge controls determine whether the workflow results are required before a change can be merged.

The final merge-control step is a desired security enforcement point. Branch protection and required status checks must be independently verified before they can be treated as implemented controls.

## 6. Existing Security Controls and Evidence

| Control | Documented implementation | Evidence status |
|---|---|---|
| Workflow permissions | Global `contents: read` permission | Documented in workflow |
| Action pinning | Third-party actions pinned to full commit SHAs | Documented in workflow |
| Concurrency | Superseded workflow runs can be cancelled | Documented in workflow |
| Automated testing | pytest executed locally | Validated; three tests passed |
| Static analysis | Semgrep executed locally | Validated using synthetic vulnerability cases |
| Secret scanning | Gitleaks executed locally | Validated using a synthetic secret |
| Dependency auditing | pip-audit executed locally | Validated; no known vulnerabilities reported |
| Infrastructure scanning | Checkov executed locally | Validated; 63 passed, 0 failed, 9 skipped |
| Container build | Docker build step included in workflow | Execution not established; local Docker engine unavailable |
| Container user validation | Non-root verification step included | Execution not established |
| Container vulnerability scanning | Trivy step included in workflow | Hosted execution not established |
| Hosted CI execution | GitHub Actions workflow configured | Successful hosted run not established by supplied evidence |
| Branch protection | Required status checks identified as a desired control | Configuration and enforcement unverified |
| AWS deployment | No AWS deployment stage or AWS credentials configured | Outside the documented project scope |

## 7. STRIDE Threat Analysis

### CICD-01 - Compromise of a Developer or Repository Account

**STRIDE:** Spoofing, Tampering, Elevation of Privilege

**Scenario:** An attacker compromises a developer's GitHub account or an account with repository write permissions and submits malicious code or modifies workflow files.

**Potential impact:** Unauthorized source code changes, malicious workflow execution, exposure of repository data, or insertion of vulnerable application components.

**Existing controls:** The workflow uses restricted global `contents: read` permissions, automated security checks, and commit-SHA-pinned actions.

**Inherent risk:** Likelihood 4 × Impact 5 = **20 Critical**.

**Residual risk:** Likelihood 3 × Impact 5 = **15 High**.

**Rationale:** Automated checks can identify certain malicious or vulnerable changes, but they cannot reliably prevent all malicious repository modifications. Branch protection and independent review enforcement have not been verified.

**Recommended mitigation:** Enforce MFA for repository users, restrict write and administrator access, require reviewed pull requests, protect the main branch, and require successful security checks before merging.

### CICD-02 - Unauthorized Workflow Modification

**STRIDE:** Tampering, Elevation of Privilege

**Scenario:** An attacker modifies the GitHub Actions workflow to remove security checks, introduce malicious commands, weaken permissions, or exfiltrate data available to the runner.

**Potential impact:** Security validation bypass, malicious build execution, or exposure of workflow-accessible information.

**Existing controls:** Workflow configuration is stored in version control. Global workflow permissions are restricted to `contents: read`, and actions are pinned to full commit SHAs.

**Inherent risk:** Likelihood 4 × Impact 5 = **20 Critical**.

**Residual risk:** Likelihood 3 × Impact 5 = **15 High**.

**Rationale:** Restricted permissions and pinned actions reduce certain risks, but a malicious workflow change can still alter pipeline behavior. Required branch protection and workflow review enforcement are not verified.

**Recommended mitigation:** Protect workflow files using CODEOWNERS and mandatory review, restrict workflow modification permissions, require protected-branch checks, and monitor changes to workflow definitions.

### CICD-03 - Compromise of a Third-Party GitHub Action

**STRIDE:** Spoofing, Tampering, Information Disclosure

**Scenario:** A third-party GitHub Action becomes compromised or contains malicious code. The compromised action executes within a workflow runner.

**Potential impact:** Unauthorized access to runner data, workflow tokens, source code, or any secrets available to the job.

**Existing controls:** Actions are pinned to full commit SHAs, reducing the risk of unexpected changes to a referenced version.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** SHA pinning improves dependency integrity, but it does not guarantee that the pinned commit is safe or free from vulnerabilities.

**Recommended mitigation:** Review third-party action source code and permissions, minimize the number of external actions, monitor security advisories, and periodically update pinned SHAs through reviewed changes.

### CICD-04 - Exposure or Misuse of Workflow Tokens and Secrets

**STRIDE:** Spoofing, Information Disclosure, Elevation of Privilege

**Scenario:** Malicious workflow code or an attacker obtains a GitHub Actions token or a future repository secret through logs, environment variables, compromised actions, or unsafe script handling.

**Potential impact:** Unauthorized repository operations, access to protected information, or compromise of connected services.

**Existing controls:** The workflow uses a global `contents: read` permission and does not configure AWS deployment credentials or an AWS deployment stage.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Restricted token permissions and the absence of AWS deployment credentials reduce the current impact. Workflow tokens still require protection, and future integration of secrets or deployment credentials would change the threat exposure.

**Recommended mitigation:** Apply job-level least-privilege permissions, avoid unnecessary secrets, use short-lived federated credentials for future cloud integrations, and prevent sensitive values from being written to workflow logs.

### CICD-05 - Vulnerable or Malicious Software Dependency

**STRIDE:** Tampering, Information Disclosure, Elevation of Privilege

**Scenario:** An application dependency contains a known vulnerability or is replaced with a malicious package. The pipeline downloads and uses the affected dependency.

**Potential impact:** Application compromise, execution of malicious code during build or runtime, and possible exposure of application data.

**Existing controls:** pip-audit is included and was executed locally. The local audit reported no known vulnerabilities.

**Inherent risk:** Likelihood 4 × Impact 5 = **20 Critical**.

**Residual risk:** Likelihood 3 × Impact 5 = **15 High**.

**Rationale:** Dependency auditing helps identify known vulnerabilities, but it does not guarantee that packages are trustworthy or that newly disclosed vulnerabilities will be detected immediately.

**Recommended mitigation:** Pin dependency versions, maintain lock files and hashes where appropriate, review dependency changes, monitor security advisories, and consider software composition analysis and provenance controls.

### CICD-06 - Secret Exposure Through Source Code or Build Logs

**STRIDE:** Information Disclosure, Spoofing

**Scenario:** A developer accidentally commits a secret, or a workflow prints sensitive environment variables or credentials to logs.

**Potential impact:** Unauthorized access to external services, repositories, or future deployment environments.

**Existing controls:** Gitleaks is included in the pipeline and was locally validated using a synthetic secret.

**Inherent risk:** Likelihood 4 × Impact 5 = **20 Critical**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Secret scanning can detect known secret patterns, but it cannot guarantee detection of every credential or prevent secrets from being exposed through all execution paths.

**Recommended mitigation:** Prevent secrets from being committed, use a dedicated secret manager for runtime credentials, restrict log access, rotate exposed credentials immediately, and introduce pre-commit scanning where appropriate.

### CICD-07 - Incomplete or Bypassed Security Validation

**STRIDE:** Tampering, Repudiation, Elevation of Privilege

**Scenario:** A workflow job is skipped, fails to execute, or is not configured as a mandatory merge requirement. A vulnerable change is merged without successful security validation.

**Potential impact:** Vulnerable code or infrastructure configuration is accepted into the main branch without the intended checks.

**Existing controls:** The workflow defines automated test, static analysis, secret scanning, dependency audit, infrastructure scanning, and container security jobs. Local validation has been performed for several tools.

**Inherent risk:** Likelihood 4 × Impact 5 = **20 Critical**.

**Residual risk:** Likelihood 3 × Impact 5 = **15 High**.

**Rationale:** The workflow contains the intended checks, but successful hosted execution, branch protection, required status checks, and merge-blocking behavior have not been established by the supplied evidence.

**Recommended mitigation:** Verify successful hosted workflow runs, configure required status checks, protect the main branch, test that failed checks block merging, and monitor skipped or cancelled jobs.

### CICD-08 - Container Image Vulnerability or Unsafe Runtime Configuration

**STRIDE:** Tampering, Information Disclosure, Elevation of Privilege

**Scenario:** The container image contains vulnerable packages, an unsafe runtime configuration, or an application process running with unnecessary privileges.

**Potential impact:** Container compromise, unauthorized access to application data, or exploitation of the container host environment.

**Existing controls:** The workflow defines Docker image build, non-root user verification, and Trivy vulnerability scanning steps.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 3 × Impact 5 = **15 High**.

**Rationale:** The checks are present in the workflow definition, but their successful hosted execution is not established. Local Docker execution was unavailable, so container build and scan results cannot be claimed as validated.

**Recommended mitigation:** Verify hosted container build and Trivy execution, use trusted and maintained base images, minimize image contents, run as a non-root user, and define an appropriate vulnerability remediation policy.

### CICD-09 - Compromise of the GitHub Actions Runner

**STRIDE:** Spoofing, Tampering, Information Disclosure, Elevation of Privilege

**Scenario:** Malicious code or a compromised dependency executes within a runner and attempts to access other job data, workflow tokens, or the execution environment.

**Potential impact:** Exposure of repository content and workflow credentials, malicious artifact creation, or interference with subsequent pipeline execution.

**Existing controls:** The documented pipeline uses GitHub Actions execution and restricts global workflow permissions to `contents: read`. No self-hosted runner is documented.

**Inherent risk:** Likelihood 3 × Impact 5 = **15 High**.

**Residual risk:** Likelihood 2 × Impact 5 = **10 High**.

**Rationale:** Restricted token permissions reduce the value of compromised runner access, but workflow code and dependencies still execute within a runner environment.

**Recommended mitigation:** Keep jobs isolated, minimize token permissions, avoid passing sensitive data between jobs unnecessarily, use trusted runner environments, and review artifact handling.

### CICD-10 - Loss of Pipeline Availability or Security Evidence

**STRIDE:** Denial of Service, Repudiation

**Scenario:** Workflow execution is disrupted, logs become unavailable, or security scan results are not retained or accessible during an investigation.

**Potential impact:** Delayed software delivery, inability to verify security checks, and reduced incident investigation capability.

**Existing controls:** GitHub Actions records workflow runs and job outcomes. The workflow includes concurrency controls to cancel superseded runs.

**Inherent risk:** Likelihood 2 × Impact 3 = **6 Medium**.

**Residual risk:** Likelihood 2 × Impact 3 = **6 Medium**.

**Rationale:** Workflow run records provide execution history, but the supplied evidence does not establish a separate long-term evidence archive or recovery procedure.

**Recommended mitigation:** Define evidence retention requirements, preserve important scan reports and release records, monitor workflow failures, and document a recovery process for pipeline disruption.

## 8. Important Exclusions and Limitations

- The pipeline does not include an AWS deployment stage.
- AWS access keys, OIDC role assumption, and production deployment credentials are not part of the documented implementation.
- Successful hosted GitHub Actions execution has not been established by the supplied evidence.
- Branch protection and required status-check enforcement remain unverified.
- Docker image build and Trivy execution have not been validated locally because Docker Engine was unavailable.
- Local test and scanner results do not establish that every future workflow execution will pass.
- No claim is made that a successful scan proves the absence of vulnerabilities or malicious code.
- Recommended controls must not be described as implemented until separately configured and verified.

## 9. Assessment Conclusion

The documented CI/CD pipeline provides a layered security validation design covering application tests, static analysis, secret scanning, dependency auditing, infrastructure scanning, and container security. Restricted workflow permissions and commit-SHA-pinned actions provide additional protection against unnecessary workflow access and unexpected action changes.

The most significant residual concerns are repository and workflow compromise, vulnerable dependencies, secret exposure, incomplete merge enforcement, and the unverified execution of container security checks.

The priority should be to verify hosted workflow execution, establish branch protection and mandatory security checks, and confirm that container build and vulnerability scanning operate as intended.

The assessment should be reviewed whenever workflow permissions, third-party actions, repository access, dependency management, runner configuration, or release controls change.