# STRIDE Threat Modeling Reference

## 1. Purpose

STRIDE is used to identify security threats across system components, identities, data flows, and trust boundaries.

The six categories are:

| Category | Security property | Description |
|---|---|---|
| Spoofing | Authentication | An attacker impersonates a legitimate identity or system |
| Tampering | Integrity | An attacker modifies data, configuration, code, or system behavior without authorization |
| Repudiation | Accountability | An actor performs an action that cannot be reliably attributed or investigated |
| Information Disclosure | Confidentiality | Sensitive information is exposed to an unauthorized party |
| Denial of Service | Availability | A system or resource becomes unavailable or degraded |
| Elevation of Privilege | Authorization | An actor obtains permissions beyond those intended |

## 2. Spoofing

Consider whether an attacker can impersonate:

- An AWS IAM principal.
- A trusted cross-account role caller.
- A GitHub Actions workflow or repository identity.
- An application or administrative identity.
- A legitimate service communicating across a trust boundary.

Example scenarios:

- Stolen source-account credentials are used to request role assumption.
- A compromised repository credential is used to modify a workflow.
- A workload uses an unauthorized identity to access another service.

Relevant controls may include MFA, narrowly scoped IAM permissions, role trust restrictions, ExternalId conditions, temporary credentials, and protected repository access.

## 3. Tampering

Consider unauthorized modification of:

- IAM trust policies and permissions.
- Terraform configuration and infrastructure state.
- VPC routes, security groups, and NACLs.
- Application code and build artifacts.
- GitHub Actions workflow definitions.
- Dependencies and container images.

Example scenarios:

- An unauthorized change weakens a cross-account role trust policy.
- A malicious Terraform change exposes a private workload.
- A compromised dependency modifies application behavior.

Relevant controls may include least privilege, code review, pinned GitHub Actions, security scanning, controlled infrastructure changes, and integrity verification.

## 4. Repudiation

Consider whether security-relevant actions can be attributed to a specific identity and reconstructed.

Example scenarios:

- Cross-account role activity cannot be attributed to the initiating principal.
- Infrastructure changes lack sufficient audit records.
- Pipeline changes cannot be linked to a repository actor or workflow execution.

Relevant controls may include CloudTrail, workflow logs, protected audit records, identity attribution, and retention policies.

The existence of a logging service does not automatically establish complete event coverage, retention adequacy, or effective review.

## 5. Information Disclosure

Consider exposure of:

- AWS credentials and temporary session credentials.
- ExternalId values and sensitive IAM configuration.
- Terraform state, variable files, and saved plans.
- Application and database credentials.
- CI/CD secrets and environment variables.
- Build artifacts, logs, and sensitive configuration.
- Database records and internal network information.

Example scenarios:

- Sensitive Terraform files are accidentally committed.
- A pipeline log reveals a secret.
- A compromised application accesses database information beyond its intended purpose.

Relevant controls may include secret management, encryption, restrictive IAM policies, repository ignore rules, secret scanning, and controlled log access.

## 6. Denial of Service

Consider disruption of:

- Cross-account access and administrative operations.
- Application availability and network connectivity.
- Database availability and capacity.
- Build and security scanning workflows.
- AWS API access and supporting dependencies.

Example scenarios:

- Excessive requests consume application or infrastructure capacity.
- A malicious change disrupts the deployment pipeline.
- A network configuration change interrupts application-to-database connectivity.

Relevant controls may include availability architecture, resource limits, monitoring, backups, change control, and recovery procedures.

## 7. Elevation of Privilege

Consider whether an actor can obtain permissions beyond their intended scope.

Example scenarios:

- A source principal gains broader target-account permissions than intended.
- A compromised workload obtains excessive IAM permissions.
- A workflow with unnecessary write permissions modifies protected repository content.
- A Terraform execution identity can modify unrelated AWS resources.

Relevant controls may include least privilege, restrictive trust policies, permission boundaries where appropriate, scoped workflow permissions, code review, and periodic access review.

## 8. Applying STRIDE to the portfolio

| Project | High-value STRIDE areas |
|---|---|
| Project 01 - IAM | Spoofing, Tampering, Repudiation, Information Disclosure, Elevation of Privilege |
| Project 02 - VPC | Tampering, Information Disclosure, Denial of Service, Elevation of Privilege, Spoofing |
| Project 03 - CI/CD | Spoofing, Tampering, Repudiation, Information Disclosure, Denial of Service, Elevation of Privilege |

Not every STRIDE category must produce a separate threat for every component. Record categories that are relevant to the actual architecture and explain meaningful exclusions where necessary.

## 9. STRIDE analysis quality checklist

- [ ] Components and data flows are identified.
- [ ] Trust boundaries are explicit.
- [ ] Authentication and authorization are considered separately.
- [ ] Sensitive data and credentials are identified.
- [ ] Administrative and external entry points are assessed.
- [ ] Logging and attribution limitations are considered.
- [ ] Availability dependencies are considered.
- [ ] Privilege escalation paths are examined.
- [ ] Existing controls are distinguished from proposed controls.
- [ ] Residual risks are recorded.