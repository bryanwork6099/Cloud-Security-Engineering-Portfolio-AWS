# CI/CD Security Policy

## 1. Purpose

This policy defines the security enforcement standards for the CI/CD Security Pipeline.

It establishes:

- Security checks required before code integration.
- Blocking and warning conditions.
- Vulnerability remediation expectations.
- False-positive handling.
- Security exception approval and review.
- Developer responsibilities.
- Additional requirements for regulated environments.

The policy is designed to make security enforcement consistent, measurable, and repeatable.

## 2. Scope

This policy applies to the Project 03 CI/CD Security Pipeline and its associated:

- Python application source code.
- Python dependencies.
- Terraform infrastructure configuration.
- Docker container configuration and images.
- GitHub Actions workflows.
- Local developer commit controls.
- Security reports and exception records.

## 3. Security Enforcement Levels

The pipeline uses three enforcement levels.

| Level | Meaning | Expected Behavior |
|---|---|---|
| Block | A security requirement must be satisfied | Pipeline job fails |
| Warn | A finding requires attention but does not automatically stop integration | Finding is reported for review |
| Review | A human decision is required | Documented review and approval |

Blocking controls should be used for high-confidence findings that represent unacceptable risk.

Warnings should not become a substitute for fixing known exploitable vulnerabilities.

## 4. Control Enforcement Policy

| Security Control | Tool | Enforcement | Policy |
|---|---|---|---|
| Secret detection | Gitleaks | Block | Detected secrets must be removed and genuine credentials rotated |
| Local commit protection | pre-commit | Block | Failed secret scanning prevents the commit |
| Static application security | Semgrep | Block | Configured insecure patterns must be remediated |
| Unit testing | pytest | Block | All required tests must pass |
| Dependency auditing | pip-audit | Block | Known dependency vulnerabilities must be reviewed and remediated |
| Infrastructure security | Checkov | Block | Failed mandatory policies must be resolved or formally excepted |
| Container identity | Dockerfile validation | Block | Application must not run as root |
| Container vulnerabilities | Trivy | Block | Critical findings must be resolved or formally assessed |
| Workflow permissions | GitHub Actions | Enforce | Workflow permissions must follow least privilege |
| Action integrity | SHA pinning | Enforce | Third-party actions must use full commit SHAs |

## 5. Blocking Criteria

The following conditions should fail the relevant pipeline job:

### 5.1 Secret Detection

- A credential or sensitive token is detected.
- A test credential is mistakenly committed.
- A secret scan cannot complete successfully.

Genuine exposed credentials must be revoked or rotated. Removing the value from the latest commit is not sufficient if it has already been exposed.

### 5.2 Static Application Security Testing

- A configured security rule detects an insecure code pattern.
- A blocking Semgrep scan returns findings.
- The SAST tool fails to execute.

### 5.3 Dependency Security

- A known vulnerability is identified by pip-audit.
- Dependency resolution fails.
- The audit cannot complete.

Findings must be reviewed for affected versions, exploitability, and available fixed versions.

### 5.4 Infrastructure Security

- A mandatory Checkov policy fails.
- Terraform configuration cannot be parsed.
- The infrastructure scan cannot complete.

A documented exception may be considered only when the risk is understood and compensating controls are defined.

### 5.5 Container Security

- The Dockerfile does not configure the application to run as a non-root user.
- Trivy identifies a Critical vulnerability under the configured blocking policy.
- The image cannot be built or scanned.

A scan failure caused by infrastructure or tool availability must not be reported as a successful security scan.

## 6. Warning and Review Conditions

The following conditions should be reviewed even when they do not automatically block a build:

- Low- or medium-severity findings outside the configured blocking policy.
- Unfixed vulnerabilities excluded by the current Trivy configuration.
- New security exceptions.
- Potential false positives.
- Tool upgrades that change detection behavior.
- Security findings that require application-owner context.
- Changes to security rules or workflow permissions.

Warnings must remain visible in logs or reports.

## 7. False-Positive Management

False positives must be investigated rather than automatically suppressed.

### Required investigation

1. Identify the tool and finding.
2. Record the rule ID, package, file, or resource.
3. Review the finding and relevant source context.
4. Determine whether the detection is genuinely incorrect.
5. Identify any alternative security risk.
6. Document the justification.
7. Obtain the appropriate review.
8. Re-run the relevant security check.

### Suppression requirements

Any suppression must:

- Be narrowly scoped.
- Reference the affected finding or resource.
- Include a clear technical justification.
- Identify compensating controls where necessary.
- Include an owner.
- Include a review or expiry date.

Broad exclusions should be avoided because they can hide future findings.

## 8. Security Exception Management

Exceptions are temporary risk-management decisions, not permanent security approvals.

The Project 03 Checkov exceptions are maintained in:

`policies/exceptions/README.md`

Each exception should record:

| Field | Requirement |
|---|---|
| Exception ID | Unique identifier |
| Finding | Tool and policy or rule ID |
| Affected resource | File, resource, package, or component |
| Justification | Technical and operational rationale |
| Risk | Potential security impact |
| Compensating controls | Measures reducing the risk |
| Owner | Person responsible for the exception |
| Approval | Reviewer or approval authority |
| Review date | Next scheduled review |
| Expiry | Target date for removal or reassessment |

### Exception review

Exceptions should be reassessed when:

- The affected resource changes.
- A new security capability becomes available.
- The underlying risk increases.
- Compensating controls are removed.
- The review date or expiry date is reached.

Exceptions should be removed when the original security requirement can be met.

## 9. Vulnerability Remediation Priorities

| Severity | Expected Priority | Required Action |
|---|---|---|
| Critical | Immediate | Investigate and remediate before release |
| High | Urgent | Prioritize remediation and assess exposure |
| Medium | Planned | Schedule remediation based on risk |
| Low | Routine | Track and address through normal maintenance |
| Informational | Review | Evaluate whether the finding requires action |

Actual remediation deadlines should be defined by the organization's risk-management policy, regulatory obligations, and operational context.

## 10. Developer Responsibilities

Developers are responsible for:

- Keeping credentials out of source code.
- Running local security checks before submitting changes.
- Resolving blocking findings.
- Updating vulnerable dependencies.
- Maintaining secure Terraform and Docker configurations.
- Reviewing security scan results.
- Documenting justified exceptions.
- Avoiding broad security-rule exclusions.

Security tooling should provide actionable feedback that helps developers fix issues without unnecessary disruption.

## 11. CI/CD Administrator Responsibilities

Pipeline administrators are responsible for:

- Maintaining GitHub Actions workflows.
- Restricting workflow permissions.
- Pinning third-party actions to full commit SHAs.
- Updating security tooling.
- Reviewing pipeline failures.
- Maintaining required branch status checks.
- Reviewing security exceptions.
- Protecting workflow and repository configuration.

Changes to security enforcement must be reviewed and tested before adoption.

## 12. Regulated Environment Considerations

Organizations operating under regulatory or contractual requirements may need additional controls.

Recommended enhancements include:

- Centralized security finding management.
- Formal exception approval.
- Immutable audit records.
- Software Bill of Materials (SBOM) generation.
- Signed container images.
- Build provenance and attestations.
- Separation of development and production permissions.
- Controlled deployment approvals.
- Retention policies for security logs and reports.
- Evidence of periodic access and policy reviews.

The controls in this portfolio project are technical demonstrations. They do not independently establish compliance with a regulatory framework or certification standard.

## 13. Policy Review

This policy should be reviewed:

- When security controls change.
- When new scanning tools are introduced.
- When pipeline architecture changes.
- Following a security incident.
- At least quarterly for this portfolio project.

Policy changes should be committed through the central GitHub repository and reviewed alongside the relevant implementation changes.

## 14. Current Policy Implementation Status

| Policy Area | Status |
|---|---|
| Secret scanning enforcement | Implemented and locally tested |
| Pre-commit protection | Implemented and locally tested |
| SAST blocking | Implemented and locally tested |
| Unit-test enforcement | Implemented and locally tested |
| Dependency auditing | Implemented and locally tested |
| Terraform security scanning | Implemented and locally tested |
| Non-root container configuration | Implemented |
| Trivy Critical vulnerability enforcement | Configured; hosted validation pending |
| Restricted workflow permissions | Configured; hosted validation pending |
| SHA-pinned actions | Configured and statically validated |
| Formal branch protection | Pending |
| Negative pull-request testing | Pending |

**Policy status:** Defined and documented. Final operational enforcement requires successful hosted CI execution and verified GitHub branch protection.